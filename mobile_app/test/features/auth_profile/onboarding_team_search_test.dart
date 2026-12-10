import 'package:arenahub/core/theme/app_theme.dart';
import 'package:arenahub/features/auth_profile/domain/entities/user_entity.dart';
import 'package:arenahub/features/auth_profile/domain/repositories/auth_repository.dart';
import 'package:arenahub/features/auth_profile/domain/usecases/auth_usecases.dart';
import 'package:arenahub/features/auth_profile/presentation/pages/onboarding_page.dart';
import 'package:arenahub/features/auth_profile/presentation/providers/auth_provider.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  testWidgets('OnboardingPage supports searching team suggestions and adding custom teams', (tester) async {
    final repo = MockAuthRepository();
    when(() => repo.loadSettings()).thenReturn(const AppSettingsEntity());
    when(() => repo.searchTeams(query: any(named: 'query'))).thenAnswer(
      (invocation) async {
        final q = (invocation.namedArguments[#query] as String? ?? '').toLowerCase();
        const items = [
          TeamSuggestionEntity(name: 'Liverpool', league: 'Premier League'),
          TeamSuggestionEntity(
            name: 'Saigon Phantom',
            sport: 'Esports',
            game: 'AoV',
            league: 'ĐTDV / AIC',
          ),
        ];
        if (q.isEmpty) return items;
        return items.where((t) => t.name.toLowerCase().contains(q)).toList();
      },
    );
    when(
      () => repo.updatePreferences(
        favoriteSports: any(named: 'favoriteSports'),
        favoriteTeams: any(named: 'favoriteTeams'),
        isLoggedIn: any(named: 'isLoggedIn'),
      ),
    ).thenAnswer((_) async => const Right(null));

    final auth = AuthProvider(
      repository: repo,
      loginUseCase: LoginUseCase(repo),
      registerUseCase: RegisterUseCase(repo),
      restoreSessionUseCase: RestoreSessionUseCase(repo),
      updatePreferencesUseCase: UpdatePreferencesUseCase(repo),
    );

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: auth,
        child: MaterialApp(
          theme: AppTheme.build(Brightness.light),
          home: const OnboardingPage(editing: true),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Popular suggestions initially visible
    expect(find.text('Liverpool'), findsOneWidget);
    expect(find.text('Saigon Phantom'), findsOneWidget);

    // Search for an existing team suggestion
    await tester.enterText(find.byType(TextField), 'Saigon');
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();
    expect(find.text('Saigon Phantom'), findsOneWidget);
    await tester.tap(find.text('Saigon Phantom'));
    await tester.pump();
    expect(find.text('1/20'), findsOneWidget);

    // Search for a custom team not in suggestions and add it
    await tester.enterText(find.byType(TextField), 'FC Da Nang');
    await tester.pump(const Duration(milliseconds: 260));
    await tester.pumpAndSettle();
    expect(find.text('Thêm "FC Da Nang" vào đội yêu thích'), findsOneWidget);
    await tester.tap(find.text('Thêm "FC Da Nang" vào đội yêu thích'));
    await tester.pumpAndSettle();
    expect(find.text('FC Da Nang'), findsOneWidget);
    expect(find.text('2/20'), findsOneWidget);
  });
}
