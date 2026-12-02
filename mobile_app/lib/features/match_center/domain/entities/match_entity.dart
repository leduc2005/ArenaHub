class TeamInfoEntity {
  const TeamInfoEntity({
    required this.name,
    this.code = '?',
    this.logoUrl,
  });

  final String name;
  final String code;
  final String? logoUrl;
}

class MatchStatEntity {
  const MatchStatEntity({
    required this.label,
    required this.home,
    required this.away,
    this.unit = '',
  });

  final String label;
  final num home;
  final num away;
  final String unit;
}

class MatchEventEntity {
  const MatchEventEntity({
    required this.type,
    required this.text,
    this.minute,
    this.addedTime,
    this.recordedAt,
    this.homeScore,
    this.awayScore,
  });

  final String type;
  final String text;
  final int? minute;
  final int? addedTime;
  final DateTime? recordedAt;
  final int? homeScore;
  final int? awayScore;
}

class MatchCommentEntity {
  const MatchCommentEntity({
    required this.id,
    required this.matchId,
    required this.displayName,
    required this.content,
    this.createdAt,
  });

  final String id;
  final String matchId;
  final String displayName;
  final String content;
  final DateTime? createdAt;
}

class MatchEntity {
  const MatchEntity({
    required this.id,
    required this.sportType,
    this.game = 'Football',
    required this.league,
    required this.status,
    required this.homeTeam,
    required this.awayTeam,
    this.startTime,
    this.minute,
    this.minuteOrGame,
    this.homeScore,
    this.awayScore,
    this.simulated = false,
    this.liveEstimated = false,
    this.revision = 0,
    this.source,
    this.sourceUrl,
    this.highlightVideoId,
    this.stats = const [],
    this.events = const [],
  });

  final String id;
  final String sportType; // 'Football' | 'Esports'
  final String game; // 'Football' | 'LoL' | 'Valorant' | 'AoV'
  final String league;
  final String status; // 'LIVE' | 'UPCOMING' | 'FINISHED'
  final TeamInfoEntity homeTeam;
  final TeamInfoEntity awayTeam;
  final DateTime? startTime;
  final int? minute;
  final String? minuteOrGame;
  final int? homeScore;
  final int? awayScore;
  final bool simulated;
  final bool liveEstimated;
  final int revision;
  final String? source;
  final String? sourceUrl;
  final String? highlightVideoId;
  final List<MatchStatEntity> stats;
  final List<MatchEventEntity> events;

  bool get isLive => status == 'LIVE';
  bool get isUpcoming => status == 'UPCOMING';
  bool get isFinished => status == 'FINISHED';
}
