class VideoHighlightEntity {
  const VideoHighlightEntity({
    required this.videoId,
    required this.title,
    required this.category,
    this.game = 'Football',
    required this.league,
    required this.channel,
    required this.thumbnailUrl,
    this.publishedAt,
  });

  final String videoId;
  final String title;
  final String category; // 'Football' | 'Esports'
  final String game; // 'Football' | 'LoL' | 'Valorant' | 'AoV'
  final String league;
  final String channel;
  final String thumbnailUrl;
  final DateTime? publishedAt;
}

class HighlightsPageEntity {
  const HighlightsPageEntity({
    required this.items,
    required this.leagues,
    required this.hasMore,
  });

  final List<VideoHighlightEntity> items;
  final List<String> leagues;
  final bool hasMore;
}

class HighlightDetailEntity {
  const HighlightDetailEntity({
    required this.video,
    required this.related,
  });

  final VideoHighlightEntity video;
  final List<VideoHighlightEntity> related;
}
