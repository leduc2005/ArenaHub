import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/match_entity.dart';
import '../repositories/match_repository.dart';

class GetMatchesParams {
  const GetMatchesParams({
    required this.dateFrom,
    required this.dateTo,
    this.sportType = '',
    this.game = '',
    this.status = '',
    this.league = '',
  });

  final String dateFrom;
  final String dateTo;
  final String sportType;
  final String game;
  final String status;
  final String league;
}

class GetMatchesUseCase extends UseCase<List<MatchEntity>, GetMatchesParams> {
  GetMatchesUseCase(this._repository);
  final MatchRepository _repository;

  @override
  Future<Either<Failure, List<MatchEntity>>> call(GetMatchesParams params) =>
      _repository.getMatches(
        dateFrom: params.dateFrom,
        dateTo: params.dateTo,
        sportType: params.sportType,
        game: params.game,
        status: params.status,
        league: params.league,
      );
}

class GetMatchDetailUseCase extends UseCase<MatchEntity, String> {
  GetMatchDetailUseCase(this._repository);
  final MatchRepository _repository;

  @override
  Future<Either<Failure, MatchEntity>> call(String params) =>
      _repository.getMatchDetail(params);
}

class SimulateMatchEventParams {
  const SimulateMatchEventParams({required this.matchId, this.forceGoal = false});
  final String matchId;
  final bool forceGoal;
}

class SimulateMatchEventUseCase
    extends UseCase<MatchEntity, SimulateMatchEventParams> {
  SimulateMatchEventUseCase(this._repository);
  final MatchRepository _repository;

  @override
  Future<Either<Failure, MatchEntity>> call(SimulateMatchEventParams params) =>
      _repository.simulateMatchEvent(
        params.matchId,
        forceGoal: params.forceGoal,
      );
}

class GetMatchCommentsUseCase
    extends UseCase<List<MatchCommentEntity>, String> {
  GetMatchCommentsUseCase(this._repository);
  final MatchRepository _repository;

  @override
  Future<Either<Failure, List<MatchCommentEntity>>> call(String params) =>
      _repository.getMatchComments(params);
}

class PostMatchCommentParams {
  const PostMatchCommentParams({required this.matchId, required this.content});
  final String matchId;
  final String content;
}

class PostMatchCommentUseCase
    extends UseCase<MatchCommentEntity, PostMatchCommentParams> {
  PostMatchCommentUseCase(this._repository);
  final MatchRepository _repository;

  @override
  Future<Either<Failure, MatchCommentEntity>> call(
    PostMatchCommentParams params,
  ) =>
      _repository.postMatchComment(
        matchId: params.matchId,
        content: params.content,
      );
}
