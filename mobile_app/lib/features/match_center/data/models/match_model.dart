import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/match_entity.dart';

class TeamInfoModel extends TeamInfoEntity {
  const TeamInfoModel({
    required super.name,
    super.code = '?',
    super.logoUrl,
  });

  factory TeamInfoModel.fromEntity(TeamInfoEntity e) =>
      TeamInfoModel(name: e.name, code: e.code, logoUrl: e.logoUrl);

  factory TeamInfoModel.fromJson(JsonMap json) => TeamInfoModel(
        name: '${json['name'] ?? 'Chưa xác định'}',
        code: '${json['code'] ?? '?'}',
        logoUrl: json['logoUrl'] as String?,
      );

  JsonMap toJson() => {
        'name': name,
        'code': code,
        if (logoUrl != null) 'logoUrl': logoUrl,
      };
}

class MatchStatModel extends MatchStatEntity {
  const MatchStatModel({
    required super.label,
    required super.home,
    required super.away,
    super.unit = '',
  });

  factory MatchStatModel.fromEntity(MatchStatEntity e) =>
      MatchStatModel(label: e.label, home: e.home, away: e.away, unit: e.unit);

  factory MatchStatModel.fromJson(JsonMap json) => MatchStatModel(
        label: '${json['label'] ?? ''}',
        home: (json['home'] as num?) ?? 0,
        away: (json['away'] as num?) ?? 0,
        unit: '${json['unit'] ?? ''}',
      );

  JsonMap toJson() => {
        'label': label,
        'home': home,
        'away': away,
        'unit': unit,
      };
}

class MatchEventModel extends MatchEventEntity {
  const MatchEventModel({
    required super.type,
    required super.text,
    super.minute,
    super.addedTime,
    super.recordedAt,
    super.homeScore,
    super.awayScore,
  });

  factory MatchEventModel.fromEntity(MatchEventEntity e) => MatchEventModel(
        type: e.type,
        text: e.text,
        minute: e.minute,
        addedTime: e.addedTime,
        recordedAt: e.recordedAt,
        homeScore: e.homeScore,
        awayScore: e.awayScore,
      );

  factory MatchEventModel.fromJson(JsonMap json) => MatchEventModel(
        type: '${json['type'] ?? 'EVENT'}',
        text: '${json['text'] ?? json['description'] ?? ''}',
        minute: (json['minute'] as num?)?.toInt(),
        addedTime: (json['addedTime'] as num?)?.toInt(),
        recordedAt: DateTime.tryParse('${json['recordedAt'] ?? ''}'),
        homeScore: (json['homeScore'] as num?)?.toInt(),
        awayScore: (json['awayScore'] as num?)?.toInt(),
      );

  JsonMap toJson() => {
        'type': type,
        'text': text,
        if (minute != null) 'minute': minute,
        if (addedTime != null) 'addedTime': addedTime,
        if (recordedAt != null) 'recordedAt': recordedAt!.toIso8601String(),
        if (homeScore != null) 'homeScore': homeScore,
        if (awayScore != null) 'awayScore': awayScore,
      };
}

class MatchCommentModel extends MatchCommentEntity {
  const MatchCommentModel({
    required super.id,
    required super.matchId,
    required super.displayName,
    required super.content,
    super.createdAt,
  });

  factory MatchCommentModel.fromJson(JsonMap json) => MatchCommentModel(
        id: '${json['id'] ?? ''}',
        matchId: '${json['matchId'] ?? ''}',
        displayName: '${json['displayName'] ?? json['userName'] ?? 'Khán giả'}',
        content: '${json['content'] ?? ''}',
        createdAt: DateTime.tryParse('${json['createdAt'] ?? ''}'),
      );
}

class MatchModel extends MatchEntity {
  const MatchModel({
    required super.id,
    required super.sportType,
    super.game = 'Football',
    required super.league,
    required super.status,
    required super.homeTeam,
    required super.awayTeam,
    super.startTime,
    super.minute,
    super.minuteOrGame,
    super.homeScore,
    super.awayScore,
    super.simulated = false,
    super.liveEstimated = false,
    super.revision = 0,
    super.source,
    super.sourceUrl,
    super.highlightVideoId,
    super.stats = const [],
    super.events = const [],
  });

  factory MatchModel.fromEntity(MatchEntity e) => MatchModel(
        id: e.id,
        sportType: e.sportType,
        game: e.game,
        league: e.league,
        status: e.status,
        homeTeam: e.homeTeam,
        awayTeam: e.awayTeam,
        startTime: e.startTime,
        minute: e.minute,
        minuteOrGame: e.minuteOrGame,
        homeScore: e.homeScore,
        awayScore: e.awayScore,
        simulated: e.simulated,
        liveEstimated: e.liveEstimated,
        revision: e.revision,
        source: e.source,
        sourceUrl: e.sourceUrl,
        highlightVideoId: e.highlightVideoId,
        stats: e.stats,
        events: e.events,
      );

  factory MatchModel.fromJson(JsonMap json) {
    final sportType = '${json['sportType'] ?? 'Football'}';
    return MatchModel(
      id: '${json['id'] ?? ''}',
      sportType: sportType,
      game: '${json['game'] ?? (sportType == 'Esports' ? 'LoL' : 'Football')}',
      league: '${json['league'] ?? json['tournamentName'] ?? ''}',
      status: '${json['status'] ?? 'UPCOMING'}',
      homeTeam: json['homeTeam'] is Map
          ? TeamInfoModel.fromJson(asJsonMap(json['homeTeam']))
          : const TeamInfoModel(name: 'Đội nhà'),
      awayTeam: json['awayTeam'] is Map
          ? TeamInfoModel.fromJson(asJsonMap(json['awayTeam']))
          : const TeamInfoModel(name: 'Đội khách'),
      startTime: DateTime.tryParse('${json['startTime'] ?? ''}'),
      minute: (json['minute'] as num?)?.toInt(),
      minuteOrGame: json['minuteOrGame'] as String?,
      homeScore: (json['homeScore'] as num?)?.toInt(),
      awayScore: (json['awayScore'] as num?)?.toInt(),
      simulated: json['simulated'] == true,
      liveEstimated: json['liveEstimated'] == true,
      revision: (json['revision'] as num?)?.toInt() ?? 0,
      source: json['source'] as String?,
      sourceUrl: json['sourceUrl'] as String?,
      highlightVideoId: json['highlightVideoId'] as String?,
      stats: asJsonList(json['stats']).map(MatchStatModel.fromJson).toList(),
      events:
          asJsonList(json['events']).map(MatchEventModel.fromJson).toList(),
    );
  }

  JsonMap toJson() => {
        'id': id,
        'sportType': sportType,
        'game': game,
        'league': league,
        'status': status,
        'homeTeam': TeamInfoModel.fromEntity(homeTeam).toJson(),
        'awayTeam': TeamInfoModel.fromEntity(awayTeam).toJson(),
        if (startTime != null) 'startTime': startTime!.toIso8601String(),
        if (minute != null) 'minute': minute,
        if (minuteOrGame != null) 'minuteOrGame': minuteOrGame,
        if (homeScore != null) 'homeScore': homeScore,
        if (awayScore != null) 'awayScore': awayScore,
        'simulated': simulated,
        'liveEstimated': liveEstimated,
        'revision': revision,
        if (source != null) 'source': source,
        if (sourceUrl != null) 'sourceUrl': sourceUrl,
        if (highlightVideoId != null) 'highlightVideoId': highlightVideoId,
        'stats': stats.map((s) => MatchStatModel.fromEntity(s).toJson()).toList(),
        'events':
            events.map((e) => MatchEventModel.fromEntity(e).toJson()).toList(),
      };
}
