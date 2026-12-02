import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/video_highlight_entity.dart';
import '../models/video_highlight_model.dart';

abstract class HighlightLocalDataSource {
  HighlightsPageEntity? getCachedHighlights(String key);
  Future<void> cacheHighlights(String key, HighlightsPageEntity page);
}

class HighlightLocalDataSourceImpl implements HighlightLocalDataSource {
  HighlightLocalDataSourceImpl(this._hive);
  final HiveService _hive;

  @override
  HighlightsPageEntity? getCachedHighlights(String key) {
    final raw = _hive.videosCacheBox.get(key);
    if (raw is! Map) return null;
    final json = asJsonMap(raw);
    return HighlightsPageEntity(
      items: asJsonList(json['items'])
          .map(VideoHighlightModel.fromJson)
          .toList(),
      leagues: List<String>.from(json['leagues'] as List? ?? const []),
      hasMore: json['hasMore'] == true,
    );
  }

  @override
  Future<void> cacheHighlights(String key, HighlightsPageEntity page) =>
      _hive.putWithLimit(_hive.videosCacheBox, key, {
        'items': page.items
            .map((e) => VideoHighlightModel.fromEntity(e).toJson())
            .toList(),
        'leagues': page.leagues,
        'hasMore': page.hasMore,
      });
}
