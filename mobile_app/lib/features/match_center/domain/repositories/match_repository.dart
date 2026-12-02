import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/match_entity.dart';

abstract class MatchRepository {
  List<MatchEntity>? getCachedMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  });

  Future<Either<Failure, List<MatchEntity>>> getMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  });

  Future<Either<Failure, MatchEntity>> getMatchDetail(String id);

  Future<Either<Failure, MatchEntity>> simulateMatchEvent(
    String id, {
    bool forceGoal = false,
  });

  Future<Either<Failure, List<MatchCommentEntity>>> getMatchComments(
    String matchId,
  );

  Future<Either<Failure, MatchCommentEntity>> postMatchComment({
    required String matchId,
    required String content,
  });
}
