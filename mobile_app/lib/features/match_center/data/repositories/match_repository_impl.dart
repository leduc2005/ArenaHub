import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_local_datasource.dart';
import '../datasources/match_remote_datasource.dart';

class MatchRepositoryImpl implements MatchRepository {
  MatchRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  final MatchRemoteDataSource remote;
  final MatchLocalDataSource local;
  final NetworkInfo networkInfo;

  String _key(
    String dateFrom,
    String dateTo,
    String sportType,
    String game,
    String status,
    String league,
  ) =>
      '${dateFrom}_${dateTo}_${sportType.isEmpty ? 'All' : sportType}_${game.isEmpty ? 'All' : game}_${status.isEmpty ? 'All' : status}_${league.isEmpty ? 'All' : league}';

  @override
  List<MatchEntity>? getCachedMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  }) =>
      local.getCachedMatches(
        _key(dateFrom, dateTo, sportType, game, status, league),
      );

  @override
  Future<Either<Failure, List<MatchEntity>>> getMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  }) async {
    final key = _key(dateFrom, dateTo, sportType, game, status, league);
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final matches = await remote.getMatches(
        dateFrom: dateFrom,
        dateTo: dateTo,
        sportType: sportType,
        game: game,
        status: status,
        league: league,
      );
      await local.cacheMatches(key, matches);
      return Right(matches);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải lịch thi đấu.'));
    }
  }

  @override
  Future<Either<Failure, MatchEntity>> getMatchDetail(String id) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final match = await remote.getMatchDetail(id);
      return Right(match);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải chi tiết trận đấu.'));
    }
  }

  @override
  Future<Either<Failure, MatchEntity>> simulateMatchEvent(
    String id, {
    bool forceGoal = false,
  }) async {
    try {
      final match = await remote.simulateMatchEvent(id, forceGoal: forceGoal);
      return Right(match);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể kích hoạt sự kiện mẫu.'));
    }
  }

  @override
  Future<Either<Failure, List<MatchCommentEntity>>> getMatchComments(
    String matchId,
  ) async {
    if (!await networkInfo.isConnected) {
      return const Left(OfflineFailure());
    }
    try {
      final comments = await remote.getMatchComments(matchId);
      return Right(comments);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tải bình luận trận đấu.'));
    }
  }

  @override
  Future<Either<Failure, MatchCommentEntity>> postMatchComment({
    required String matchId,
    required String content,
  }) async {
    try {
      final comment =
          await remote.postMatchComment(matchId: matchId, content: content);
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
      return const Left(ServerFailure('Không thể gửi bình luận trận đấu.'));
    }
  }
}
