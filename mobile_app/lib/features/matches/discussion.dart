import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

import '../../core/data/arena_api.dart';
import '../../core/presentation/ui.dart';
import '../account/account.dart';

class MatchDiscussion extends StatefulWidget {
  const MatchDiscussion({
    super.key,
    required this.matchId,
    required this.socket,
    required this.live,
  });
  final String matchId;
  final io.Socket socket;
  final bool live;

  @override
  State<MatchDiscussion> createState() => _MatchDiscussionState();
}

class _MatchDiscussionState extends State<MatchDiscussion> {
  late final String path =
      '/matches/${Uri.encodeComponent(widget.matchId)}/comments';
  final draft = TextEditingController();
  List<Json> comments = [];
  bool loading = true;
  bool sending = false;
  String? loadError;
  String? sendError;
  int generation = 0;

  @override
  void initState() {
    super.initState();
    widget.socket.on('match_comment_added', onComment);
    widget.socket.on('match_room_joined', onRoomJoined);
    unawaited(load());
  }

  void onComment(dynamic payload) {
    if (mounted && payload is Map && payload['matchId'] == widget.matchId) {
      merge([object(payload)]);
    }
  }

  void onRoomJoined(dynamic payload) {
    if (mounted && payload is Map && payload['matchId'] == widget.matchId) {
      unawaited(load());
    }
  }

  // A comment may arrive both through the socket and through the POST response.
  void merge(List<Json> additions) {
    final byId = {
      for (final row in [...comments, ...additions]) row['id']: row,
    };
    final result = byId.values.toList()
      ..sort((a, b) {
        final time = '${b['createdAt']}'.compareTo('${a['createdAt']}');
        return time != 0 ? time : '${b['id']}'.compareTo('${a['id']}');
      });
    setState(() => comments = result.take(100).toList());
  }

  Future<void> load() async {
    final run = ++generation;
    setState(() {
      loading = true;
      loadError = null;
    });
    try {
      final result = await context.read<ArenaStore>().request(path);
      if (mounted && generation == run) merge(objects(result['items']));
    } catch (error) {
      if (mounted && generation == run)
        setState(() => loadError = errorMessage(error));
    } finally {
      if (mounted && generation == run) setState(() => loading = false);
    }
  }

  Future<void> send() async {
    final content = draft.text.trim();
    if (content.isEmpty || sending) return;
    final store = context.read<ArenaStore>();
    setState(() {
      sending = true;
      sendError = null;
    });
    try {
      final posted = await store.request(
        path,
        method: 'POST',
        data: {'content': content},
      );
      if (!mounted) return;
      merge([posted]);
      draft.clear();
    } catch (error) {
      if (!mounted) return;
      if (error is DioException && error.response?.statusCode == 401) {
        await store.logout();
        if (mounted) await showAuth(context);
      } else {
        setState(() => sendError = errorMessage(error));
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    widget.socket.off('match_comment_added', onComment);
    widget.socket.off('match_room_joined', onRoomJoined);
    draft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final guest = context.watch<ArenaStore>().user == null;
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.live && guest)
          OutlinedButton.icon(
            onPressed: () => showAuth(context),
            icon: const Icon(Icons.login),
            label: const Text('Đăng nhập để bình luận'),
          )
        else if (widget.live) ...[
          TextField(
            controller: draft,
            maxLength: 300,
            minLines: 1,
            maxLines: 3,
            enabled: !sending,
            decoration: const InputDecoration(
              hintText: 'Bình luận về trận đấu…',
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: sending ? null : send,
              icon: const Icon(Icons.send_outlined),
              label: Text(sending ? 'Đang gửi' : 'Gửi'),
            ),
          ),
          if (sendError != null)
            Text(sendError!, style: TextStyle(color: colors.error)),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Có thể gửi bình luận khi trận đang diễn ra.',
              style: TextStyle(color: muted(context)),
            ),
          ),
        if (loading) const LinearProgressIndicator(),
        if (loadError != null) EmptyPanel(loadError!, retry: load),
        if (!loading && loadError == null && comments.isEmpty)
          const EmptyPanel(
            'Chưa có bình luận cho trận này.',
            icon: Icons.chat_bubble_outline,
          ),
        for (final comment in comments)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, top: 4),
            child: Panel(
              background: colors.surfaceContainerLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${comment['displayName']} · ${arenaTime(comment['createdAt'])}',
                    style: TextStyle(
                      color: muted(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${comment['content']}'),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
