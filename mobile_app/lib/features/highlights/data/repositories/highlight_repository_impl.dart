import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/video_highlight_entity.dart';
import '../../domain/repositories/highlight_repository.dart';
import '../datasources/highlight_local_datasource.dart';
import '../datasources/highlight_remote_datasource.dart';

class HighlightRepositoryImpl implements HighlightRepository {
  HighlightRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  final HighlightRemoteDataSource remote;
  final HighlightLocalDataSource local;
  final NetworkInfo networkInfo;

  String _key(String category, String game, String league, int page) =>
      '${category.isEmpty ? 'All' : category}_${game.isEmpty ? 'All' : game}_${league.isEmpty ? 'All' : league}_$page';

  @override
  HighlightsPageEntity? getCachedHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  }) =>
      local.getCachedHighlights(_key(category, game, league, page));

  @override
  Future<Either<Failure, HighlightsPageEntity>> getHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  }) async {
    final key = _key(category, game, league, page);
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final result = await remote.getHighlights(
        category: category,
        game: game,
        league: league,
        page: page,
      );
      await local.cacheHighlights(key, result);
      return Right(result);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không tải được danh sách Highlights.'));
    }
  }

  @override
  Future<Either<Failure, HighlightDetailEntity>> getHighlightDetail(
    String videoId,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final detail = await remote.getHighlightDetail(videoId);
      return Right(detail);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không tải được chi tiết video.'));
    }
  }
}
