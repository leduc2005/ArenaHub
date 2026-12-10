import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/entities/video_highlight_entity.dart';

String formatVideoCaption(BuildContext context, VideoHighlightEntity video) {
  final date = video.publishedAt?.toLocal();
  return [
    video.channel,
    if (date != null) MaterialLocalizations.of(context).formatCompactDate(date),
  ].join(' · ');
}

class VideoHighlightCard extends StatelessWidget {
  const VideoHighlightCard({
    super.key,
    required this.video,
    this.compact = false,
    this.onTap,
  });

  final VideoHighlightEntity video;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final handleTap = onTap ??
        () => context.push(
              '/video/${Uri.encodeComponent(video.videoId)}',
              extra: video,
            );

    if (compact) {
      return Panel(
        padding: const EdgeInsets.all(10),
        onTap: handleTap,
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 124,
                height: 70,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ArenaImage(
                      video.thumbnailUrl,
                      esports: video.category == 'Esports',
                    ),
                    const Center(
                      child: CircleAvatar(
                        backgroundColor: Color(0xAA0F172A),
                        radius: 16,
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategoryLabel(video.category, game: video.game),
                  const SizedBox(height: 4),
                  Text(
                    video.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatVideoCaption(context, video),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: mutedColor(context), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Panel(
      padding: EdgeInsets.zero,
      onTap: handleTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ArenaImage(
                    video.thumbnailUrl,
                    esports: video.category == 'Esports',
                  ),
                  const Center(
                    child: CircleAvatar(
                      backgroundColor: Color(0xB80F172A),
                      radius: 26,
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    top: 10,
                    child: CategoryLabel(video.category, game: video.game),
                  ),
                  if (video.league.isNotEmpty)
                    Positioned(
                      left: 10,
                      right: 10,
                      bottom: 10,
                      child: Align(
                        alignment: Alignment.bottomRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xCC0F172A),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            video.league,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  formatVideoCaption(context, video),
                  style: TextStyle(color: mutedColor(context), fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
