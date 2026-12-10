import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/video_highlight_entity.dart';

class VideoHighlightModel extends VideoHighlightEntity {
  const VideoHighlightModel({
    required super.videoId,
    required super.title,
    required super.category,
    super.game = 'Football',
    required super.league,
    required super.channel,
    required super.thumbnailUrl,
    super.publishedAt,
  });

  factory VideoHighlightModel.fromEntity(VideoHighlightEntity entity) =>
      VideoHighlightModel(
        videoId: entity.videoId,
        title: entity.title,
        category: entity.category,
        game: entity.game,
        league: entity.league,
        channel: entity.channel,
        thumbnailUrl: entity.thumbnailUrl,
        publishedAt: entity.publishedAt,
      );

  factory VideoHighlightModel.fromJson(JsonMap json) {
    final id = '${json['videoId'] ?? json['youtubeVideoId'] ?? ''}';
    final category = '${json['category'] ?? 'Football'}';
    return VideoHighlightModel(
      videoId: id,
      title: '${json['title'] ?? ''}',
      category: category,
      game: '${json['game'] ?? (category == 'Esports' ? 'LoL' : 'Football')}',
      league: '${json['league'] ?? json['tournamentName'] ?? ''}',
      channel: '${json['channel'] ?? 'YouTube'}',
      thumbnailUrl:
          '${json['thumbnailUrl'] ?? 'https://i.ytimg.com/vi/$id/hqdefault.jpg'}',
      publishedAt: DateTime.tryParse('${json['publishedAt'] ?? ''}'),
    );
  }

  JsonMap toJson() => {
        'videoId': videoId,
        'title': title,
        'category': category,
        'game': game,
        'league': league,
        'channel': channel,
        'thumbnailUrl': thumbnailUrl,
        if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
      };
}
