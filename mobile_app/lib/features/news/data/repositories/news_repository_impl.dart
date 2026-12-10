import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/news_repository.dart';
import '../datasources/news_local_datasource.dart';
import '../datasources/news_remote_datasource.dart';

class NewsRepositoryImpl implements NewsRepository {
  NewsRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  final NewsRemoteDataSource remote;
  final NewsLocalDataSource local;
  final NetworkInfo networkInfo;

  String _key({
    required String category,
    required String region,
    required String game,
    required String search,
    required List<String> teams,
    required int page,
  }) =>
      '${category.isEmpty ? 'All' : category}_${region.isEmpty ? 'All' : region}_${game.isEmpty ? 'All' : game}_${search.trim()}_${teams.join(',')}_$page';

  @override
  NewsPageEntity? getCachedNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  }) =>
      local.getCachedNews(
        _key(
          category: category,
          region: region,
          game: game,
          search: search,
          teams: teams,
          page: page,
        ),
      );

  @override
  Future<Either<Failure, NewsPageEntity>> getNews({
    String category = '',
    String region = '',
    String game = '',
    String search = '',
    List<String> teams = const [],
    int page = 1,
  }) async {
    final key = _key(
      category: category,
      region: region,
      game: game,
      search: search,
      teams: teams,
      page: page,
    );
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final result = await remote.getNews(
        category: category,
        region: region,
        game: game,
        search: search,
        teams: teams,
        page: page,
      );
      await local.cacheNews(key, result);
      return Right(result);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải danh sách tin tức.'));
    }
  }

  @override
  ArticleEntity? getCachedArticle(String id) => local.getCachedArticle(id);

  @override
  Future<Either<Failure, ArticleEntity>> getArticleDetail(String id) async {
    if (!await networkInfo.isConnected) {
      final cached = local.getCachedArticle(id);
      return cached != null ? Right(cached) : const Left(OfflineFailure());
    }
    try {
      final article = await remote.getArticleDetail(id);
      await local.cacheArticle(article);
      return Right(article);
    } on OfflineException catch (e) {
      final cached = local.getCachedArticle(id);
      return cached != null ? Right(cached) : Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải chi tiết bài viết.'));
    }
  }

  @override
  ArticleCommentsPageEntity? getCachedComments(String articleId) =>
      local.getCachedComments(articleId);

  @override
  Future<Either<Failure, ArticleCommentsPageEntity>> getComments(
    String articleId,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final comments = await remote.getComments(articleId);
      await local.cacheComments(articleId, comments);
      return Right(comments);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải bình luận bài viết.'));
    }
  }

  @override
  Future<Either<Failure, ArticleCommentEntity>> postComment({
    required String articleId,
    required String content,
  }) async {
    try {
      final comment =
          await remote.postComment(articleId: articleId, content: content);
      return Right(comment);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể gửi bình luận.'));
    }
  }

  @override
  List<ArticleEntity> getBookmarks() => local.getBookmarks();

  @override
  bool isBookmarked(String articleId) => local.isBookmarked(articleId);

  @override
  Future<List<ArticleEntity>> toggleBookmark(ArticleEntity article) =>
      local.toggleBookmark(article);
}
