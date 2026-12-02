import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/video_highlight_entity.dart';

abstract class HighlightRepository {
  HighlightsPageEntity? getCachedHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  });

  Future<Either<Failure, HighlightsPageEntity>> getHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  });

  Future<Either<Failure, HighlightDetailEntity>> getHighlightDetail(
    String videoId,
  );
}
