import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/standings_entity.dart';
import 'match_model.dart';

class CompetitionModel extends CompetitionEntity {
  const CompetitionModel({
    required super.slug,
    required super.name,
    required super.code,
  });

  factory CompetitionModel.fromJson(JsonMap json) => CompetitionModel(
    slug: '${json['slug'] ?? ''}',
    name: '${json['name'] ?? ''}',
    code: '${json['code'] ?? ''}',
  );
}

class StandingEntryModel extends StandingEntryEntity {
  const StandingEntryModel({
    required super.teamId,
    required super.teamName,
    required super.rank,
    required super.played,
    required super.wins,
    required super.draws,
    required super.losses,
    required super.goalsFor,
    required super.goalsAgainst,
    required super.goalDifference,
    required super.points,
    super.abbreviation,
    super.logoUrl,
    super.group,
    super.note,
  });

  factory StandingEntryModel.fromJson(JsonMap json) => StandingEntryModel(
    teamId: '${json['teamId'] ?? ''}',
    teamName: '${json['teamName'] ?? ''}',
    abbreviation: '${json['abbreviation'] ?? ''}',
    logoUrl: json['logoUrl'] as String?,
    group: '${json['group'] ?? ''}',
    rank: (json['rank'] as num?)?.toInt() ?? 0,
    played: (json['played'] as num?)?.toInt() ?? 0,
    wins: (json['wins'] as num?)?.toInt() ?? 0,
    draws: (json['draws'] as num?)?.toInt() ?? 0,
    losses: (json['losses'] as num?)?.toInt() ?? 0,
    goalsFor: (json['goalsFor'] as num?)?.toInt() ?? 0,
    goalsAgainst: (json['goalsAgainst'] as num?)?.toInt() ?? 0,
    goalDifference: (json['goalDifference'] as num?)?.toInt() ?? 0,
    points: (json['points'] as num?)?.toInt() ?? 0,
    note: '${json['note'] ?? ''}',
  );
}

class StandingsModel extends StandingsEntity {
  const StandingsModel({
    required super.competition,
    required super.season,
    required super.items,
  });

  factory StandingsModel.fromJson(JsonMap json) => StandingsModel(
    competition: CompetitionModel.fromJson(asJsonMap(json['competition'])),
    season: '${json['season'] ?? ''}',
    items: asJsonList(json['items']).map(StandingEntryModel.fromJson).toList(),
  );
}

class PlayerModel extends PlayerEntity {
  const PlayerModel({
    required super.id,
    required super.name,
    super.shortName,
    super.jersey,
    super.position,
    super.positionCode,
    super.nationality,
    super.flagUrl,
    super.headshotUrl,
    super.age,
  });

  factory PlayerModel.fromJson(JsonMap json) => PlayerModel(
    id: '${json['id'] ?? ''}',
    name: '${json['name'] ?? ''}',
    shortName: '${json['shortName'] ?? ''}',
    jersey: '${json['jersey'] ?? ''}',
    position: '${json['position'] ?? ''}',
    positionCode: '${json['positionCode'] ?? ''}',
    nationality: '${json['nationality'] ?? ''}',
    flagUrl: json['flagUrl'] as String?,
    headshotUrl: json['headshotUrl'] as String?,
    age: (json['age'] as num?)?.toInt(),
  );
}

class TeamPositionModel extends TeamPositionEntity {
  const TeamPositionModel({
    required super.league,
    required super.leagueSlug,
    required super.rank,
    required super.points,
    required super.played,
    super.group,
  });

  factory TeamPositionModel.fromJson(JsonMap json) => TeamPositionModel(
    league: '${json['league'] ?? ''}',
    leagueSlug: '${json['leagueSlug'] ?? ''}',
    rank: (json['rank'] as num?)?.toInt() ?? 0,
    points: (json['points'] as num?)?.toInt() ?? 0,
    played: (json['played'] as num?)?.toInt() ?? 0,
    group: '${json['group'] ?? ''}',
  );
}

class TeamProfileModel extends TeamProfileEntity {
  const TeamProfileModel({
    required super.id,
    required super.name,
    required super.primaryLeague,
    required super.positions,
    required super.players,
    required super.upcoming,
    required super.results,
    super.abbreviation,
    super.logoUrl,
    super.color,
    super.alternateColor,
  });

  factory TeamProfileModel.fromJson(JsonMap json) {
    final team = asJsonMap(json['team']);
    return TeamProfileModel(
      id: '${team['id'] ?? ''}',
      name: '${team['name'] ?? ''}',
      abbreviation: '${team['abbreviation'] ?? ''}',
      logoUrl: team['logoUrl'] as String?,
      color: '${team['color'] ?? ''}',
      alternateColor: '${team['alternateColor'] ?? ''}',
      primaryLeague: '${team['primaryLeague'] ?? ''}',
      positions: asJsonList(json['positions'])
          .map(TeamPositionModel.fromJson)
          .toList(),
      players: asJsonList(json['players']).map(PlayerModel.fromJson).toList(),
      upcoming: asJsonList(json['upcoming']).map(MatchModel.fromJson).toList(),
      results: asJsonList(json['results']).map(MatchModel.fromJson).toList(),
    );
  }
}
