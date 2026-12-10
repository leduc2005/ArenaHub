import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/article_entity.dart';

class ArticleModel extends ArticleEntity {
  const ArticleModel({
    required super.id,
    required super.title,
    required super.summary,
    required super.category,
    super.game = 'Football',
    super.region = 'VN',
    super.contentHtml = '',
    super.thumbnailUrl,
    super.tags = const [],
    super.sourceName = 'ArenaHub',
    super.sourceUrl,
    super.publishedAt,
    super.readingTimeMinutes = 1,
    super.commentCount = 0,
    super.featured = false,
  });

  factory ArticleModel.fromEntity(ArticleEntity entity) => ArticleModel(
        id: entity.id,
        title: entity.title,
        summary: entity.summary,
        category: entity.category,
        game: entity.game,
        region: entity.region,
        contentHtml: entity.contentHtml,
        thumbnailUrl: entity.thumbnailUrl,
        tags: entity.tags,
        sourceName: entity.sourceName,
        sourceUrl: entity.sourceUrl,
        publishedAt: entity.publishedAt,
        readingTimeMinutes: entity.readingTimeMinutes,
        commentCount: entity.commentCount,
        featured: entity.featured,
      );

  factory ArticleModel.fromJson(JsonMap json) {
    final category = '${json['category'] ?? 'Football'}';
    return ArticleModel(
      id: '${json['id'] ?? ''}',
      title: '${json['title'] ?? ''}',
      summary: '${json['summary'] ?? ''}',
      category: category,
      game: '${json['game'] ?? (category == 'Esports' ? 'LoL' : 'Football')}',
      region: '${json['region'] ?? 'VN'}',
      contentHtml: '${json['contentHtml'] ?? ''}',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      tags: List<String>.from(json['tags'] as List? ?? const []),
      sourceName: '${json['sourceName'] ?? 'ArenaHub'}',
      sourceUrl: json['sourceUrl'] as String?,
      publishedAt: DateTime.tryParse('${json['publishedAt'] ?? ''}'),
      readingTimeMinutes: (json['readingTimeMinutes'] as num?)?.toInt() ?? 1,
      commentCount: (json['commentCount'] as num?)?.toInt() ?? 0,
      featured: json['featured'] == true,
    );
  }

  JsonMap toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'category': category,
        'game': game,
        'region': region,
        'contentHtml': contentHtml,
        if (thumbnailUrl != null) 'thumbnailUrl': thumbnailUrl,
        'tags': tags,
        'sourceName': sourceName,
        if (sourceUrl != null) 'sourceUrl': sourceUrl,
        if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
        'readingTimeMinutes': readingTimeMinutes,
        'commentCount': commentCount,
        'featured': featured,
      };
}

class ArticleCommentModel extends ArticleCommentEntity {
  const ArticleCommentModel({
    required super.id,
    required super.displayName,
    required super.content,
    super.createdAt,
  });

  factory ArticleCommentModel.fromJson(JsonMap json) => ArticleCommentModel(
        id: '${json['id'] ?? ''}',
        displayName: '${json['displayName'] ?? json['userName'] ?? 'Độc giả'}',
        content: '${json['content'] ?? ''}',
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      );

  JsonMap toJson() => {
        'id': id,
        'displayName': displayName,
        'content': content,
        if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      };
}
