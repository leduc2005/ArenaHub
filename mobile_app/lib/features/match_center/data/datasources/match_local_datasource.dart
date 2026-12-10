import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/match_entity.dart';
import '../models/match_model.dart';

abstract class MatchLocalDataSource {
  List<MatchModel>? getCachedMatches(String key);
  Future<void> cacheMatches(String key, List<MatchEntity> matches);
}

class MatchLocalDataSourceImpl implements MatchLocalDataSource {
  MatchLocalDataSourceImpl(this._hive);
  final HiveService _hive;

  @override
  List<MatchModel>? getCachedMatches(String key) {
    final raw = _hive.matchesCacheBox.get(key);
    if (raw is! Map) return null;
    final json = asJsonMap(raw);
    return asJsonList(json['items']).map(MatchModel.fromJson).toList();
  }

  @override
  Future<void> cacheMatches(String key, List<MatchEntity> matches) =>
      _hive.putWithLimit(_hive.matchesCacheBox, key, {
        'items':
            matches.map((e) => MatchModel.fromEntity(e).toJson()).toList(),
      });
}
