import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../auth_profile/presentation/providers/auth_provider.dart';
import '../../../auth_profile/presentation/widgets/auth_bottom_sheet.dart';
import '../providers/live_match_provider.dart';

class MatchDiscussionView extends StatefulWidget {
  const MatchDiscussionView({super.key});

  @override
  State<MatchDiscussionView> createState() => _MatchDiscussionViewState();
}

class _MatchDiscussionViewState extends State<MatchDiscussionView> {
  final _draft = TextEditingController();
  String? _sendError;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _draft.text.trim();
    if (text.isEmpty) return;
    setState(() => _sendError = null);
    final provider = context.read<LiveMatchProvider>();
    final failure = await provider.postComment(text);
    if (!mounted) return;
    if (failure == null) {
      _draft.clear();
      return;
    }
    if (failure is AuthFailure) {
      await context.read<AuthProvider>().logout();
      if (mounted) await showAuthBottomSheet(context);
    } else {
      setState(() => _sendError = failure.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final liveProvider = context.watch<LiveMatchProvider>();
    final match = liveProvider.match;
    final isLive = match?.isLive ?? false;
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isLive && !auth.isLoggedIn)
          OutlinedButton.icon(
            onPressed: () => showAuthBottomSheet(context),
            icon: const Icon(Icons.login),
            label: const Text('Đăng nhập để bình luận trực tiếp'),
          )
        else if (isLive) ...[
          TextField(
            controller: _draft,
            maxLength: 300,
            minLines: 1,
            maxLines: 3,
            enabled: !liveProvider.sendingComment,
            decoration: const InputDecoration(
              hintText: 'Thảo luận trực tiếp về diễn biến trận đấu…',
            ),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: liveProvider.sendingComment ? null : _send,
              icon: const Icon(Icons.send_rounded, size: 18),
              label: Text(liveProvider.sendingComment ? 'Đang gửi…' : 'Gửi'),
            ),
          ),
          if (_sendError != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(_sendError!, style: TextStyle(color: colors.error)),
            ),
        ] else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Chỉ có thể gửi bình luận khi trận đấu đang diễn ra (LIVE).',
              style: TextStyle(color: mutedColor(context)),
            ),
          ),
        const SizedBox(height: 10),
        if (liveProvider.loadingComments && liveProvider.comments.isEmpty)
          const ShimmerCardList(count: 2, height: 68),
        if (liveProvider.commentsError != null && match != null)
          OfflineBanner(
            message: liveProvider.commentsError!,
            onRetry: () => liveProvider.loadComments(match.id),
          ),
        if (!liveProvider.loadingComments &&
            liveProvider.commentsError == null &&
            liveProvider.comments.isEmpty)
          const EmptyPanel(
            'Chưa có bình luận cho trận đấu này.',
            icon: Icons.chat_bubble_outline,
          ),
        for (final comment in liveProvider.comments)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${comment.displayName} · ${arenaTime(comment.createdAt?.toIso8601String())}',
                    style: TextStyle(
                      color: mutedColor(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(comment.content),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
