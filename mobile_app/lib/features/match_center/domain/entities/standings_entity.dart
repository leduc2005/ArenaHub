import 'match_entity.dart';

class CompetitionEntity {
  const CompetitionEntity({
    required this.slug,
    required this.name,
    required this.code,
  });

  final String slug;
  final String name;
  final String code;
}

class StandingEntryEntity {
  const StandingEntryEntity({
    required this.teamId,
    required this.teamName,
    required this.rank,
    required this.played,
    required this.wins,
    required this.draws,
    required this.losses,
    required this.goalsFor,
    required this.goalsAgainst,
    required this.goalDifference,
    required this.points,
    this.abbreviation = '',
    this.logoUrl,
    this.group = '',
    this.note = '',
  });

  final String teamId;
  final String teamName;
  final String abbreviation;
  final String? logoUrl;
  final String group;
  final int rank;
  final int played;
  final int wins;
  final int draws;
  final int losses;
  final int goalsFor;
  final int goalsAgainst;
  final int goalDifference;
  final int points;
  final String note;
}

class StandingsEntity {
  const StandingsEntity({
    required this.competition,
    required this.season,
    required this.items,
  });

  final CompetitionEntity competition;
  final String season;
  final List<StandingEntryEntity> items;
}

class PlayerEntity {
  const PlayerEntity({
    required this.id,
    required this.name,
    this.shortName = '',
    this.jersey = '',
    this.position = '',
    this.positionCode = '',
    this.nationality = '',
    this.flagUrl,
    this.headshotUrl,
    this.age,
  });

  final String id;
  final String name;
  final String shortName;
  final String jersey;
  final String position;
  final String positionCode;
  final String nationality;
  final String? flagUrl;
  final String? headshotUrl;
  final int? age;
}

class TeamPositionEntity {
  const TeamPositionEntity({
    required this.league,
    required this.leagueSlug,
    required this.rank,
    required this.points,
    required this.played,
    this.group = '',
  });

  final String league;
  final String leagueSlug;
  final int rank;
  final int points;
  final int played;
  final String group;
}

class TeamProfileEntity {
  const TeamProfileEntity({
    required this.id,
    required this.name,
    required this.primaryLeague,
    required this.positions,
    required this.players,
    required this.upcoming,
    required this.results,
    this.abbreviation = '',
    this.logoUrl,
    this.color = '',
    this.alternateColor = '',
  });

  final String id;
  final String name;
  final String abbreviation;
  final String? logoUrl;
  final String color;
  final String alternateColor;
  final String primaryLeague;
  final List<TeamPositionEntity> positions;
  final List<PlayerEntity> players;
  final List<MatchEntity> upcoming;
  final List<MatchEntity> results;
}
