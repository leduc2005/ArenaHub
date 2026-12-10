import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../../../core/error/failures.dart';
import '../../../../core/lifecycle/app_lifecycle_observer.dart';
import '../../../../core/network/socket_service.dart';
import '../../../../core/storage/hive_service.dart';
import '../../data/models/match_model.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/usecases/match_usecases.dart';

class LiveMatchProvider extends ChangeNotifier {
  LiveMatchProvider({
    required this.getMatchDetailUseCase,
    required this.simulateMatchEventUseCase,
    required this.getMatchCommentsUseCase,
    required this.postMatchCommentUseCase,
    required this.socketService,
    required this.lifecycleObserver,
  });

  final GetMatchDetailUseCase getMatchDetailUseCase;
  final SimulateMatchEventUseCase simulateMatchEventUseCase;
  final GetMatchCommentsUseCase getMatchCommentsUseCase;
  final PostMatchCommentUseCase postMatchCommentUseCase;
  final SocketService socketService;
  final AppLifecycleObserver lifecycleObserver;

  MatchEntity? _match;
  List<MatchCommentEntity> _comments = const [];
  io.Socket? _socket;
  StreamSubscription<AppLifecycleState>? _lifecycleSub;
  Timer? _flashTimer;

  bool _connected = false;
  int _viewerCount = 0;
  bool _refreshing = false;
  bool _simulating = false;
  bool _loadingComments = false;
  bool _sendingComment = false;
  bool _scoreGlow = false;
  String? _refreshError;
  String? _commentsError;
  bool _disposed = false;

  MatchEntity? get match => _match;
  List<MatchCommentEntity> get comments => _comments;
  bool get connected => _connected;
  int get viewerCount => _viewerCount;
  bool get refreshing => _refreshing;
  bool get simulating => _simulating;
  bool get loadingComments => _loadingComments;
  bool get sendingComment => _sendingComment;
  bool get scoreGlow => _scoreGlow;
  String? get refreshError => _refreshError;
  String? get commentsError => _commentsError;

  Future<void> init(String matchId, {MatchEntity? initial}) async {
    _match = initial;
    _connectSocket(matchId);
    _lifecycleSub = lifecycleObserver.stream.listen((state) {
      if (state == AppLifecycleState.paused) {
        _socket?.emit('leave_match_room', {'matchId': matchId});
        _socket?.disconnect();
      } else if (state == AppLifecycleState.resumed) {
        _socket?.connect();
        unawaited(refresh(matchId));
      }
    });
    await Future.wait([
      refresh(matchId),
      loadComments(matchId),
    ]);
  }

  void _connectSocket(String matchId) {
    _socket?.dispose();
    final socket = socketService.createMatchSocket();
    _socket = socket;

    socket
      ..onConnect((_) {
        socket.emit('join_match_room', {'matchId': matchId});
      })
      ..onDisconnect((_) {
        _connected = false;
        _notify();
      })
      ..on('match_room_joined', (payload) {
        if (payload is Map && payload['matchId'] == matchId) {
          _connected = true;
          _notify();
          unawaited(loadComments(matchId));
        }
      })
      ..on('viewer_count', (payload) {
        if (payload is Map && payload['matchId'] == matchId) {
          _viewerCount = (payload['count'] as num?)?.toInt() ?? 0;
          _notify();
        }
      })
      ..on('match_live_updated', (payload) {
        if (payload is! Map || payload['id'] != matchId) return;
        _applyUpdate(MatchModel.fromJson(asJsonMap(payload)), fromSocket: true);
      })
      ..on('match_comment_added', (payload) {
        if (payload is! Map || payload['matchId'] != matchId) return;
        _mergeComments([MatchCommentModel.fromJson(asJsonMap(payload))]);
      })
      ..connect();
  }

  void _applyUpdate(MatchEntity next, {bool fromSocket = false}) {
    if (_disposed) return;
    final current = _match;
    if (current != null &&
        current.id == next.id &&
        next.revision < current.revision) {
      return;
    }
    final scoreChanged = current != null &&
        (next.homeScore != current.homeScore ||
            next.awayScore != current.awayScore);
    _match = next;
    _refreshError = null;
    if (fromSocket) _connected = true;
    if (scoreChanged) {
      _scoreGlow = true;
      _flashTimer?.cancel();
      _flashTimer = Timer(const Duration(milliseconds: 600), () {
        _scoreGlow = false;
        _notify();
      });
    }
    _notify();
  }

  Future<void> refresh(String matchId) async {
    if (_refreshing) return;
    _refreshing = true;
    _refreshError = null;
    _notify();

    final result = await getMatchDetailUseCase(matchId);
    result.fold(
      (failure) => _refreshError = failure.message,
      (data) => _applyUpdate(data),
    );
    _refreshing = false;
    _notify();
  }

  Future<String?> triggerSimulatedEvent({bool forceGoal = false}) async {
    final current = _match;
    if (current == null || _simulating) return null;
    _simulating = true;
    _notify();

    final result = await simulateMatchEventUseCase(
      SimulateMatchEventParams(matchId: current.id, forceGoal: forceGoal),
    );
    String? errorMessage;
    result.fold(
      (failure) => errorMessage = failure.message,
      (updated) => _applyUpdate(updated),
    );
    _simulating = false;
    _notify();
    return errorMessage;
  }

  Future<void> loadComments(String matchId) async {
    _loadingComments = true;
    _commentsError = null;
    _notify();

    final result = await getMatchCommentsUseCase(matchId);
    result.fold(
      (failure) => _commentsError = failure.message,
      _mergeComments,
    );
    _loadingComments = false;
    _notify();
  }

  void _mergeComments(List<MatchCommentEntity> incoming) {
    final byId = <String, MatchCommentEntity>{
      for (final item in _comments) item.id: item,
      for (final item in incoming) item.id: item,
    };
    final sorted = byId.values.toList()
      ..sort((a, b) {
        final ta = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final tb = b.createdAt?.millisecondsSinceEpoch ?? 0;
        final cmp = tb.compareTo(ta);
        return cmp != 0 ? cmp : b.id.compareTo(a.id);
      });
    _comments = sorted.take(100).toList();
    _notify();
  }

  Future<Failure?> postComment(String content) async {
    final current = _match;
    final trimmed = content.trim();
    if (current == null || trimmed.isEmpty || _sendingComment) return null;

    _sendingComment = true;
    _notify();

    final result = await postMatchCommentUseCase(
      PostMatchCommentParams(matchId: current.id, content: trimmed),
    );
    Failure? failure;
    result.fold(
      (f) => failure = f,
      (created) => _mergeComments([created]),
    );
    _sendingComment = false;
    _notify();
    return failure;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _flashTimer?.cancel();
    _lifecycleSub?.cancel();
    if (_match != null) {
      _socket?.emit('leave_match_room', {'matchId': _match!.id});
    }
    _socket?.dispose();
    super.dispose();
  }
}
