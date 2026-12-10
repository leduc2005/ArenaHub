import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/article_entity.dart';
import '../models/article_model.dart';

abstract class NewsRemoteDataSource {
  Future<NewsPageEntity> getNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  });

  Future<ArticleModel> getArticleDetail(String id);

  Future<ArticleCommentsPageEntity> getComments(String articleId);

  Future<ArticleCommentModel> postComment({
    required String articleId,
    required String content,
  });
}

class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  NewsRemoteDataSourceImpl(this._client);
  final DioClient _client;

  @override
  Future<NewsPageEntity> getNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  }) async {
    final query = <String, dynamic>{
      'page': '$page',
      if (category.isNotEmpty) 'category': category,
      if (region.isNotEmpty) 'region': region,
      if (game.isNotEmpty) 'game': game,
      if (search.trim().isNotEmpty) 'search': search.trim(),
      if (teams.isNotEmpty) 'teams': teams.join(','),
    };
    final json = await _client.get('/news', queryParameters: query);
    return NewsPageEntity(
      items: asJsonList(json['items']).map(ArticleModel.fromJson).toList(),
      page: (json['page'] as num?)?.toInt() ?? page,
      hasMore: json['hasMore'] == true,
    );
  }

  @override
  Future<ArticleModel> getArticleDetail(String id) async {
    final json = await _client.get('/news/${Uri.encodeComponent(id)}');
    return ArticleModel.fromJson(json);
  }

  @override
  Future<ArticleCommentsPageEntity> getComments(String articleId) async {
    final json =
        await _client.get('/news/${Uri.encodeComponent(articleId)}/comments');
    return ArticleCommentsPageEntity(
      items: asJsonList(json['items']).map(ArticleCommentModel.fromJson).toList(),
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  @override
  Future<ArticleCommentModel> postComment({
    required String articleId,
    required String content,
  }) async {
    final json = await _client.post(
      '/news/${Uri.encodeComponent(articleId)}/comments',
      data: {'content': content},
    );
    return ArticleCommentModel.fromJson(json);
  }
}
