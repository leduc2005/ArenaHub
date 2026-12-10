import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/article_entity.dart';
import '../models/article_model.dart';

abstract class NewsLocalDataSource {
  NewsPageEntity? getCachedNews(String cacheKey);
  Future<void> cacheNews(String cacheKey, NewsPageEntity page);
  ArticleModel? getCachedArticle(String id);
  Future<void> cacheArticle(ArticleModel article);
  ArticleCommentsPageEntity? getCachedComments(String articleId);
  Future<void> cacheComments(
    String articleId,
    ArticleCommentsPageEntity comments,
  );
  List<ArticleModel> getBookmarks();
  bool isBookmarked(String articleId);
  Future<List<ArticleModel>> toggleBookmark(ArticleEntity article);
}

class NewsLocalDataSourceImpl implements NewsLocalDataSource {
  NewsLocalDataSourceImpl(this._hive);
  final HiveService _hive;

  @override
  NewsPageEntity? getCachedNews(String cacheKey) {
    final raw = _hive.newsCacheBox.get('list:$cacheKey');
    if (raw is! Map) return null;
    final json = asJsonMap(raw);
    return NewsPageEntity(
      items: asJsonList(json['items']).map(ArticleModel.fromJson).toList(),
      page: (json['page'] as num?)?.toInt() ?? 1,
      hasMore: json['hasMore'] == true,
    );
  }

  @override
  Future<void> cacheNews(String cacheKey, NewsPageEntity page) =>
      _hive.putWithLimit(_hive.newsCacheBox, 'list:$cacheKey', {
        'items': page.items
            .map((e) => ArticleModel.fromEntity(e).toJson())
            .toList(),
        'page': page.page,
        'hasMore': page.hasMore,
      });

  @override
  ArticleModel? getCachedArticle(String id) {
    final bookmarked = _hive.bookmarksBox.get(id);
    if (bookmarked is Map) return ArticleModel.fromJson(asJsonMap(bookmarked));
    final cached = _hive.newsCacheBox.get('article:$id');
    if (cached is Map) return ArticleModel.fromJson(asJsonMap(cached));
    return null;
  }

  @override
  Future<void> cacheArticle(ArticleModel article) async {
    await _hive.putWithLimit(
      _hive.newsCacheBox,
      'article:${article.id}',
      article.toJson(),
    );
    if (_hive.bookmarksBox.containsKey(article.id)) {
      await _hive.bookmarksBox.put(article.id, article.toJson());
    }
  }

  @override
  ArticleCommentsPageEntity? getCachedComments(String articleId) {
    final raw = _hive.newsCacheBox.get('comments:$articleId');
    if (raw is! Map) return null;
    final json = asJsonMap(raw);
    return ArticleCommentsPageEntity(
      items: asJsonList(json['items']).map(ArticleCommentModel.fromJson).toList(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<void> cacheComments(
    String articleId,
    ArticleCommentsPageEntity comments,
  ) =>
      _hive.putWithLimit(_hive.newsCacheBox, 'comments:$articleId', {
        'items': comments.items
            .map((e) => ArticleCommentModel(
                  id: e.id,
                  displayName: e.displayName,
                  content: e.content,
                  createdAt: e.createdAt,
                ).toJson())
            .toList(),
        'count': comments.count,
      });

  @override
  List<ArticleModel> getBookmarks() {
    final order = List<String>.from(
      _hive.appStateBox.get('bookmark_order') as List? ?? const [],
    );
    final result = <ArticleModel>[];
    for (final id in order) {
      final raw = _hive.bookmarksBox.get(id);
      if (raw is Map) result.add(ArticleModel.fromJson(asJsonMap(raw)));
    }
    for (final key in _hive.bookmarksBox.keys) {
      final id = '$key';
      if (order.contains(id)) continue;
      final raw = _hive.bookmarksBox.get(key);
      if (raw is Map) result.add(ArticleModel.fromJson(asJsonMap(raw)));
    }
    return result;
  }

  @override
  bool isBookmarked(String articleId) =>
      _hive.bookmarksBox.containsKey(articleId);

  @override
  Future<List<ArticleModel>> toggleBookmark(ArticleEntity article) async {
    final order = List<String>.from(
      _hive.appStateBox.get('bookmark_order') as List? ?? const [],
    );
    if (_hive.bookmarksBox.containsKey(article.id)) {
      await _hive.bookmarksBox.delete(article.id);
      order.remove(article.id);
    } else {
      await _hive.bookmarksBox.put(
        article.id,
        ArticleModel.fromEntity(article).toJson(),
      );
      order.remove(article.id);
      order.insert(0, article.id);
    }
    await _hive.appStateBox.put('bookmark_order', order);
    return getBookmarks();
  }
}
