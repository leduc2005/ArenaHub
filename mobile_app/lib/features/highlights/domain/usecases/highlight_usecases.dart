import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/video_highlight_entity.dart';
import '../repositories/highlight_repository.dart';

class GetHighlightsParams {
  const GetHighlightsParams({
    this.category = '',
    this.game = '',
    this.league = '',
    this.page = 1,
  });

  final String category;
  final String game;
  final String league;
  final int page;
}

class GetHighlightsUseCase
    extends UseCase<HighlightsPageEntity, GetHighlightsParams> {
  GetHighlightsUseCase(this._repository);
  final HighlightRepository _repository;

  @override
  Future<Either<Failure, HighlightsPageEntity>> call(
    GetHighlightsParams params,
  ) =>
      _repository.getHighlights(
        category: params.category,
        game: params.game,
        league: params.league,
        page: params.page,
      );
}

class GetHighlightDetailUseCase
    extends UseCase<HighlightDetailEntity, String> {
  GetHighlightDetailUseCase(this._repository);
  final HighlightRepository _repository;

  @override
  Future<Either<Failure, HighlightDetailEntity>> call(String params) =>
      _repository.getHighlightDetail(params);
}
