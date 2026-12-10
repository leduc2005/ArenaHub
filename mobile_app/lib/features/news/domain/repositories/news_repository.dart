import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/article_entity.dart';

abstract class NewsRepository {
  NewsPageEntity? getCachedNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  });

  Future<Either<Failure, NewsPageEntity>> getNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  });

  ArticleEntity? getCachedArticle(String id);

  Future<Either<Failure, ArticleEntity>> getArticleDetail(String id);

  ArticleCommentsPageEntity? getCachedComments(String articleId);

  Future<Either<Failure, ArticleCommentsPageEntity>> getComments(
    String articleId,
  );

  Future<Either<Failure, ArticleCommentEntity>> postComment({
    required String articleId,
    required String content,
  });

  List<ArticleEntity> getBookmarks();
  bool isBookmarked(String articleId);
  Future<List<ArticleEntity>> toggleBookmark(ArticleEntity article);
}
