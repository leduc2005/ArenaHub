import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/video_highlight_entity.dart';
import '../../domain/repositories/highlight_repository.dart';
import '../../domain/usecases/highlight_usecases.dart';

class HighlightProvider extends ChangeNotifier {
  HighlightProvider({
    required this.repository,
    required this.getHighlightsUseCase,
    required this.getHighlightDetailUseCase,
  });

  final HighlightRepository repository;
  final GetHighlightsUseCase getHighlightsUseCase;
  final GetHighlightDetailUseCase getHighlightDetailUseCase;

  static const allLabel = 'Tất cả';
  static const esportsGameLabels = ['Tất cả game', 'LMHT', 'Valorant', 'Liên Quân'];

  String _category = allLabel;
  String _game = esportsGameLabels.first;
  String _league = allLabel;
  List<String> _leagues = const [];
  List<VideoHighlightEntity> _videos = const [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _sequence = 0;

  String get category => _category;
  String get game => _game;
  String get league => _league;
  List<String> get leagues => _leagues;
  List<VideoHighlightEntity> get videos => _videos;
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  bool get offline => _offline;
  String? get error => _error;

  String _apiCategory(String label) => switch (label) {
        'Bóng đá' => 'Football',
        'Esports' => 'Esports',
        _ => '',
      };

  String _apiGame(String label) => switch (label) {
        'LMHT' => 'LoL',
        'Valorant' => 'Valorant',
        'Liên Quân' => 'AoV',
        _ => '',
      };

  Future<void> selectCategory(String value) {
    if (value == _category) return Future.value();
    _category = value;
    _game = esportsGameLabels.first;
    _league = allLabel;
    return loadHighlights();
  }

  Future<void> selectGame(String value) {
    if (value == _game) return Future.value();
    _game = value;
    _league = allLabel;
    return loadHighlights();
  }

  Future<void> selectLeague(String value) {
    if (value == _league) return Future.value();
    _league = value;
    return loadHighlights();
  }

  Future<void> loadHighlights({bool append = false}) async {
    final run = ++_sequence;
    final targetPage = append ? _page + 1 : 1;
    final apiCat = _apiCategory(_category);
    final apiGame = _category == 'Esports' ? _apiGame(_game) : '';
    final apiLeague = _league == allLabel ? '' : _league;

    if (!append) {
      final cached = repository.getCachedHighlights(
        category: apiCat,
        game: apiGame,
        league: apiLeague,
        page: 1,
      );
      if (cached != null) {
        _videos = cached.items;
        _leagues = cached.leagues;
        _hasMore = cached.hasMore;
      } else {
        _videos = const [];
        _hasMore = false;
      }
    }

    _loading = true;
    _offline = false;
    _error = null;
    notifyListeners();

    final result = await getHighlightsUseCase(
      GetHighlightsParams(
        category: apiCat,
        game: apiGame,
        league: apiLeague,
        page: targetPage,
      ),
    );
    if (run != _sequence) return;

    result.fold(
      (failure) {
        _offline = failure is OfflineFailure;
        _error = failure.message;
      },
      (data) {
        _leagues = data.leagues;
        if (append) {
          final seen = _videos.map((v) => v.videoId).toSet();
          _videos = [
            ..._videos,
            ...data.items.where((v) => !seen.contains(v.videoId)),
          ];
        } else {
          _videos = data.items;
        }
        _page = targetPage;
        _hasMore = data.hasMore;
        _offline = false;
        _error = null;
      },
    );
    _loading = false;
    notifyListeners();
  }

  Future<HighlightDetailEntity?> fetchDetail(String videoId) async {
    final result = await getHighlightDetailUseCase(videoId);
    return result.fold((_) => null, (detail) => detail);
  }
}
