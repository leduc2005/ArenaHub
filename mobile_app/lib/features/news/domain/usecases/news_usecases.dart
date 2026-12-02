import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/article_entity.dart';
import '../repositories/news_repository.dart';

class GetNewsParams {
  const GetNewsParams({
    this.category = '',
    this.region = '',
    this.game = '',
    this.search = '',
    this.teams = const [],
    this.page = 1,
  });

  final String category;
  final String region;
  final String game;
  final String search;
  final List<String> teams;
  final int page;
}

class GetNewsUseCase extends UseCase<NewsPageEntity, GetNewsParams> {
  GetNewsUseCase(this._repository);
  final NewsRepository _repository;

  @override
  Future<Either<Failure, NewsPageEntity>> call(GetNewsParams params) =>
      _repository.getNews(
        category: params.category,
        region: params.region,
        game: params.game,
        search: params.search,
        teams: params.teams,
        page: params.page,
      );
}

class GetArticleDetailUseCase extends UseCase<ArticleEntity, String> {
  GetArticleDetailUseCase(this._repository);
  final NewsRepository _repository;

  @override
  Future<Either<Failure, ArticleEntity>> call(String params) =>
      _repository.getArticleDetail(params);
}

class GetArticleCommentsUseCase
    extends UseCase<ArticleCommentsPageEntity, String> {
  GetArticleCommentsUseCase(this._repository);
  final NewsRepository _repository;

  @override
  Future<Either<Failure, ArticleCommentsPageEntity>> call(String params) =>
      _repository.getComments(params);
}

class PostArticleCommentParams {
  const PostArticleCommentParams({
    required this.articleId,
    required this.content,
  });
  final String articleId;
  final String content;
}

class PostArticleCommentUseCase
    extends UseCase<ArticleCommentEntity, PostArticleCommentParams> {
  PostArticleCommentUseCase(this._repository);
  final NewsRepository _repository;

  @override
  Future<Either<Failure, ArticleCommentEntity>> call(
    PostArticleCommentParams params,
  ) =>
      _repository.postComment(
        articleId: params.articleId,
        content: params.content,
      );
}
