import 'package:arenahub/core/constants/api_constants.dart';
import 'package:arenahub/core/error/failures.dart';
import 'package:arenahub/core/theme/app_theme.dart';
import 'package:arenahub/features/match_center/domain/entities/match_entity.dart';
import 'package:arenahub/features/match_center/data/models/standings_model.dart';
import 'package:arenahub/features/match_center/domain/repositories/match_repository.dart';
import 'package:arenahub/features/match_center/domain/usecases/match_usecases.dart';
import 'package:arenahub/features/match_center/presentation/providers/match_provider.dart';
import 'package:arenahub/features/match_center/presentation/widgets/match_score_card.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockMatchRepository extends Mock implements MatchRepository {}

void main() {
  const sampleAoVMatch = MatchEntity(
    id: 'sim-aov-live',
    sportType: 'Esports',
    game: 'AoV',
    league: 'ĐTDV / AIC',
    status: 'LIVE',
    homeTeam: TeamInfoEntity(name: 'Saigon Phantom', code: 'SGP'),
    awayTeam: TeamInfoEntity(name: 'Buriram United', code: 'BRU'),
    minute: 16,
    minuteOrGame: "Ván 4 · 16'",
    homeScore: 2,
    awayScore: 1,
    simulated: true,
    revision: 3,
    highlightVideoId: 'UyiDw5Iefbg',
    stats: [MatchStatEntity(label: 'Tà Thần Caesar', home: 2, away: 1)],
  );

  test('SimulateMatchEventUseCase delegates to repository and returns updated match', () async {
    final repo = MockMatchRepository();
    when(() => repo.simulateMatchEvent('sim-aov-live', forceGoal: true))
        .thenAnswer((_) async => const Right(sampleAoVMatch));

    final useCase = SimulateMatchEventUseCase(repo);
    final result = await useCase(
      const SimulateMatchEventParams(matchId: 'sim-aov-live', forceGoal: true),
    );

    expect(result, const Right<Failure, MatchEntity>(sampleAoVMatch));
  });

  test('MatchProvider preloads 30 days before and after the selected day', () {
    final repo = MockMatchRepository();
    when(
      () => repo.getCachedMatches(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
      ),
    ).thenReturn(const []);
    when(
      () => repo.getMatches(
        dateFrom: any(named: 'dateFrom'),
        dateTo: any(named: 'dateTo'),
      ),
    ).thenAnswer((_) async => const Right([sampleAoVMatch]));

    final provider = MatchProvider(
      repository: repo,
      getMatchesUseCase: GetMatchesUseCase(repo),
    );

    expect(provider.isMultiDay, isTrue);
    expect(provider.isRollingWindow, isTrue);
    expect(provider.dateTo.difference(provider.dateFrom).inDays, 60);

    final nextDay = provider.selectedDate.add(const Duration(days: 1));
    provider.selectDate(nextDay);
    expect(provider.selectedDate, nextDay);
    expect(provider.isRollingWindow, isFalse);

    expect(MatchProvider.statusMap.containsKey('Sắp diễn ra'), isTrue);
    expect(MatchProvider.statusMap.containsKey('Lịch sắp đá'), isFalse);
    expect(currentSeasonEndDate(DateTime(2026, 12, 2)), DateTime(2027, 6, 30));
    expect(currentSeasonEndDate(DateTime(2027, 8, 1)), DateTime(2028, 6, 30));
  });

  test('StandingsModel parses ranking values and team identity', () {
    final table = StandingsModel.fromJson({
      'competition': {'slug': 'eng.1', 'name': 'Premier League', 'code': 'PL'},
      'season': '2026-27 Premier League',
      'items': [
        {
          'teamId': '359',
          'teamName': 'Arsenal',
          'rank': 1,
          'played': 14,
          'wins': 9,
          'draws': 4,
          'losses': 1,
          'goalsFor': 21,
          'goalsAgainst': 11,
          'goalDifference': 10,
          'points': 31,
        },
      ],
    });

    expect(table.competition.name, 'Premier League');
    expect(table.items.single.teamId, '359');
    expect(table.items.single.points, 31);
  });

  testWidgets(
    'MatchScoreCard renders AoV LIVE score, game badge without simulator tag and highlight indicator',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(Brightness.light),
          home: const Scaffold(body: MatchScoreCard(match: sampleAoVMatch)),
        ),
      );

      expect(find.text('LIÊN QUÂN'), findsOneWidget);
      expect(find.text('Saigon Phantom'), findsOneWidget);
      expect(find.text('Buriram United'), findsOneWidget);
      expect(find.text('2 : 1'), findsOneWidget);
      expect(find.text('SIMULATOR'), findsNothing);
      expect(find.text('Có Video Highlight'), findsOneWidget);
    },
  );
}
