class ArticleEntity {
  const ArticleEntity({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    this.game = 'Football',
    this.region = 'VN',
    this.contentHtml = '',
    this.thumbnailUrl,
    this.tags = const [],
    this.sourceName = 'ArenaHub',
    this.sourceUrl,
    this.publishedAt,
    this.readingTimeMinutes = 1,
    this.commentCount = 0,
    this.featured = false,
  });

  final String id;
  final String title;
  final String summary;
  final String category;
  final String game; // 'Football' | 'LoL' | 'Valorant' | 'AoV'
  final String region; // 'VN' | 'INTL'
  final String contentHtml;
  final String? thumbnailUrl;
  final List<String> tags;
  final String sourceName;
  final String? sourceUrl;
  final DateTime? publishedAt;
  final int readingTimeMinutes;
  final int commentCount;
  final bool featured;
}

class NewsPageEntity {
  const NewsPageEntity({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<ArticleEntity> items;
  final int page;
  final bool hasMore;
}

class ArticleCommentEntity {
  const ArticleCommentEntity({
    required this.id,
    required this.displayName,
    required this.content,
    this.createdAt,
  });

  final String id;
  final String displayName;
  final String content;
  final DateTime? createdAt;
}

class ArticleCommentsPageEntity {
  const ArticleCommentsPageEntity({
    required this.items,
    required this.count,
  });

  final List<ArticleCommentEntity> items;
  final int count;
}
