import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/video_highlight_entity.dart';
import '../models/video_highlight_model.dart';

abstract class HighlightRemoteDataSource {
  Future<HighlightsPageEntity> getHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  });

  Future<HighlightDetailEntity> getHighlightDetail(String videoId);
}

class HighlightRemoteDataSourceImpl implements HighlightRemoteDataSource {
  HighlightRemoteDataSourceImpl(this._client);
  final DioClient _client;

  @override
  Future<HighlightsPageEntity> getHighlights({
    String category = '',
    String game = '',
    String league = '',
    int page = 1,
  }) async {
    final query = <String, dynamic>{
      'page': '$page',
      if (category.isNotEmpty) 'category': category,
      if (game.isNotEmpty) 'game': game,
      if (league.isNotEmpty) 'league': league,
    };
    final json = await _client.get('/highlights', queryParameters: query);
    return HighlightsPageEntity(
      items: asJsonList(json['items'])
          .map(VideoHighlightModel.fromJson)
          .toList(),
      leagues: List<String>.from(json['leagues'] as List? ?? const []),
      hasMore: json['hasMore'] == true,
    );
  }

  @override
  Future<HighlightDetailEntity> getHighlightDetail(String videoId) async {
    final json =
        await _client.get('/highlights/${Uri.encodeComponent(videoId)}');
    final video = VideoHighlightModel.fromJson(json);
    final related = asJsonList(json['related'])
        .map(VideoHighlightModel.fromJson)
        .toList();
    return HighlightDetailEntity(video: video, related: related);
  }
}
