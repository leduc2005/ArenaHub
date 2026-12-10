import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../domain/entities/article_entity.dart';

class ArticleTile extends StatelessWidget {
  const ArticleTile({
    super.key,
    required this.article,
    this.onReturn,
  });

  final ArticleEntity article;
  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) => Panel(
        padding: const EdgeInsets.all(10),
        onTap: () async {
          await context.push(
            '/article/${Uri.encodeComponent(article.id)}',
            extra: article,
          );
          onReturn?.call();
        },
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 84,
                height: 84,
                child: ArenaImage(
                  article.thumbnailUrl,
                  esports: article.category == 'Esports',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      CategoryLabel(article.category, game: article.game),
                      RegionBadge(article.region),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        article.sourceName,
                        style: TextStyle(
                          fontSize: 12,
                          color: mutedColor(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${article.readingTimeMinutes} phút đọc',
                        style:
                            TextStyle(fontSize: 12, color: mutedColor(context)),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 12,
                            color: mutedColor(context),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${article.commentCount}',
                            style: TextStyle(
                              fontSize: 12,
                              color: mutedColor(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
