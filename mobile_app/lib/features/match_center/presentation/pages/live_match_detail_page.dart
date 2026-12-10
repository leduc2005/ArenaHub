import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/match_entity.dart';
import '../providers/live_match_provider.dart';
import '../widgets/match_discussion_view.dart';
import '../widgets/match_score_card.dart';

class LiveMatchDetailPage extends StatefulWidget {
  const LiveMatchDetailPage({
    super.key,
    required this.matchId,
    this.initial,
  });

  final String matchId;
  final MatchEntity? initial;

  @override
  State<LiveMatchDetailPage> createState() => _LiveMatchDetailPageState();
}

class _LiveMatchDetailPageState extends State<LiveMatchDetailPage> {
  late final LiveMatchProvider _liveProvider;
  String _tab = 'Diễn biến trực tiếp';

  @override
  void initState() {
    super.initState();
    _liveProvider = sl<LiveMatchProvider>();
    unawaited(_liveProvider.init(widget.matchId, initial: widget.initial));
  }

  @override
  void dispose() {
    _liveProvider.dispose();
    super.dispose();
  }

  String _eventTime(MatchEventEntity event) {
    if (event.minute != null) {
      final extra = (event.addedTime != null && event.addedTime! > 0)
          ? '+${event.addedTime}'
          : '';
      return "${event.minute}$extra'";
    }
    return arenaTime(event.recordedAt?.toIso8601String());
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
        value: _liveProvider,
        child: Consumer<LiveMatchProvider>(
          builder: (context, live, _) {
            final match = live.match;
            final showStats = _tab == 'Thống kê';
            final showDiscussion = _tab == 'Bình luận';
            final primary = Theme.of(context).colorScheme.primary;

            return Scaffold(
              appBar: AppBar(
                title: Text(match?.league ?? 'Chi tiết trận đấu'),
                actions: [
                  IconButton(
                    onPressed: live.refreshing
                        ? null
                        : () => live.refresh(widget.matchId),
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Làm mới',
                  ),
                ],
              ),
              body: ResponsiveContent(
                child: match == null
                    ? Padding(
                        padding: const EdgeInsets.all(16),
                        child: live.refreshing
                            ? const ShimmerCardList(count: 3, height: 120)
                            : EmptyPanel(
                                live.refreshError ?? 'Không tìm thấy trận đấu.',
                                retry: () => live.refresh(widget.matchId),
                              ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(19),
                              color: live.scoreGlow
                                  ? primary
                                  : Colors.transparent,
                            ),
                            child: MatchScoreCard(match: match),
                          ),
                          if (live.refreshing)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: LinearProgressIndicator(),
                            ),
                          if (live.refreshError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: OfflineBanner(
                                message: live.refreshError!,
                                onRetry: () => live.refresh(widget.matchId),
                              ),
                            ),
                          if (match.isLive)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    live.connected
                                        ? Icons.wifi_tethering_rounded
                                        : Icons.sync_rounded,
                                    size: 16,
                                    color: live.connected
                                        ? primary
                                        : mutedColor(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      match.liveEstimated
                                          ? 'Trong khung giờ dự kiến · Tỷ số có thể cập nhật trễ'
                                          : live.connected
                                              ? 'Realtime đang hoạt động${live.viewerCount > 0 ? ' · ${live.viewerCount} người xem' : ''}'
                                              : 'Đang kết nối Socket.IO…',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: mutedColor(context),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if ((match.simulated && match.isLive) ||
                              (match.highlightVideoId != null &&
                                  match.highlightVideoId!.isNotEmpty))
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (match.simulated && match.isLive)
                                    FilledButton.tonalIcon(
                                      onPressed: live.simulating
                                          ? null
                                          : () async {
                                              final error = await live
                                                  .triggerSimulatedEvent();
                                              if (error != null &&
                                                  context.mounted) {
                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(error),
                                                  ),
                                                );
                                              }
                                            },
                                      icon: live.simulating
                                          ? const SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.bolt_rounded,
                                              size: 18,
                                            ),
                                      label: Text(
                                        live.simulating
                                            ? 'Đang tạo sự kiện…'
                                            : 'Kích hoạt sự kiện mẫu',
                                      ),
                                    ),
                                  if (match.highlightVideoId != null &&
                                      match.highlightVideoId!.isNotEmpty)
                                    OutlinedButton.icon(
                                      onPressed: () => context.push(
                                        '/video/${Uri.encodeComponent(match.highlightVideoId!)}',
                                      ),
                                      icon: const Icon(
                                        Icons.play_circle_outline_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Xem Video Highlight'),
                                    ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 10),
                          Chips(
                            labels: const [
                              'Diễn biến trực tiếp',
                              'Thống kê',
                              'Bình luận',
                            ],
                            value: _tab,
                            onChanged: (value) => setState(() => _tab = value),
                          ),
                          const SizedBox(height: 12),
                          if (showDiscussion)
                            const MatchDiscussionView()
                          else if (showStats) ...[
                            if (match.stats.isEmpty)
                              const EmptyPanel(
                                'Nguồn chưa cung cấp chỉ số thống kê cho trận này.',
                                icon: Icons.bar_chart_rounded,
                              ),
                            for (final stat in match.stats)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: _StatBar(stat: stat),
                              ),
                          ] else ...[
                            if (match.events.isEmpty)
                              const EmptyPanel(
                                'Chưa có sự kiện nào được ghi nhận cho trận này.',
                                icon: Icons.timeline_rounded,
                              ),
                            for (final event in match.events)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Panel(
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 48,
                                        child: Text(
                                          _eventTime(event),
                                          style: TextStyle(
                                            color: primary,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        switch (event.type) {
                                          'SCORE' => match.sportType == 'Esports'
                                              ? Icons.military_tech_rounded
                                              : Icons.sports_soccer,
                                          'OBJECTIVE' => Icons.auto_awesome,
                                          'SCORE_UPDATE' =>
                                            Icons.scoreboard_outlined,
                                          'CARD' ||
                                          'YELLOW_CARD' ||
                                          'RED_CARD' =>
                                            Icons.style_rounded,
                                          'SUBSTITUTION' =>
                                            Icons.swap_horiz_rounded,
                                          'END' => Icons.flag_outlined,
                                          'PAUSE' =>
                                            Icons.pause_circle_outline,
                                          'START' || 'RESUME' =>
                                            Icons.play_circle_outline,
                                          _ => Icons.timer_outlined,
                                        },
                                        size: 20,
                                        color: switch (event.type) {
                                          'SCORE' => primary,
                                          'OBJECTIVE' => AppColors.indigo,
                                          'YELLOW_CARD' => AppColors.warning,
                                          'RED_CARD' => AppColors.error,
                                          _ => mutedColor(context),
                                        },
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          event.text,
                                          style: const TextStyle(height: 1.35),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
              ),
            );
          },
        ),
      );
}

class _StatBar extends StatelessWidget {
  const _StatBar({required this.stat});
  final MatchStatEntity stat;

  @override
  Widget build(BuildContext context) {
    final sum = stat.home + stat.away;
    return Panel(
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${stat.home}${stat.unit}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Expanded(
                child: Text(
                  stat.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: mutedColor(context), fontSize: 13),
                ),
              ),
              Text(
                '${stat.away}${stat.unit}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      minHeight: 7,
                      value: sum == 0 ? 0 : stat.home / sum,
                      color: AppColors.arenaRed,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 7,
                    value: sum == 0 ? 0 : stat.away / sum,
                    color: AppColors.indigo,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
