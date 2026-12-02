import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../providers/highlight_provider.dart';
import '../widgets/video_highlight_card.dart';

class VideoHighlightsPage extends StatefulWidget {
  const VideoHighlightsPage({super.key});

  @override
  State<VideoHighlightsPage> createState() => _VideoHighlightsPageState();
}

class _VideoHighlightsPageState extends State<VideoHighlightsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<HighlightProvider>().loadHighlights());
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HighlightProvider>();

    return RefreshIndicator(
      onRefresh: () => provider.loadHighlights(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          if (provider.offline ||
              (provider.error != null && provider.videos.isNotEmpty))
            OfflineBanner(
              message: provider.offline
                  ? 'Đang xem danh sách video đã lưu (Ngoại tuyến).'
                  : provider.error!,
              onRetry: () => provider.loadHighlights(),
            ),
          Chips(
            labels: const ['Tất cả', 'Bóng đá', 'Esports'],
            value: provider.category,
            onChanged: (value) => unawaited(provider.selectCategory(value)),
          ),
          if (provider.category == 'Esports') ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Chips(
                labels: HighlightProvider.esportsGameLabels,
                value: provider.game,
                onChanged: (value) => unawaited(provider.selectGame(value)),
              ),
            ),
          ],
          if (provider.leagues.isNotEmpty) ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Chips(
                labels: [HighlightProvider.allLabel, ...provider.leagues],
                value: provider.league,
                onChanged: (value) => unawaited(provider.selectLeague(value)),
              ),
            ),
          ],
          const SizedBox(height: 14),
          if (provider.loading && provider.videos.isEmpty)
            const ShimmerCardList(count: 3, height: 220),
          if (provider.error != null &&
              provider.videos.isEmpty &&
              !provider.loading)
            EmptyPanel(
              provider.error!,
              retry: () => provider.loadHighlights(),
              icon: Icons.cloud_off_outlined,
            ),
          if (!provider.loading &&
              provider.error == null &&
              provider.videos.isEmpty)
            const EmptyPanel(
              'Chưa có Video Highlight phù hợp cho bộ lọc này.',
              icon: Icons.movie_outlined,
            ),
          for (final video in provider.videos)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: VideoHighlightCard(video: video),
            ),
          if (provider.hasMore)
            OutlinedButton(
              onPressed: provider.loading
                  ? null
                  : () => provider.loadHighlights(append: true),
              child: const Text('Xem thêm video'),
            ),
        ],
      ),
    );
  }
}
