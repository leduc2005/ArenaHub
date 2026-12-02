import 'package:arenahub/core/error/failures.dart';
import 'package:arenahub/core/theme/app_theme.dart';
import 'package:arenahub/features/highlights/domain/entities/video_highlight_entity.dart';
import 'package:arenahub/features/highlights/domain/repositories/highlight_repository.dart';
import 'package:arenahub/features/highlights/domain/usecases/highlight_usecases.dart';
import 'package:arenahub/features/highlights/presentation/widgets/video_highlight_card.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockHighlightRepository extends Mock implements HighlightRepository {}

void main() {
  const sampleVideo = VideoHighlightEntity(
    videoId: 'E9-NRl_DmJM',
    title: '25 Peak VALORANT Plays from VCT 2026',
    category: 'Esports',
    game: 'Valorant',
    league: 'VCT Global',
    channel: 'VALORANT Champions Tour',
    thumbnailUrl: '',
  );

  test('GetHighlightDetailUseCase returns detail with related videos', () async {
    final repo = MockHighlightRepository();
    const detail = HighlightDetailEntity(video: sampleVideo, related: [sampleVideo]);
    when(() => repo.getHighlightDetail('E9-NRl_DmJM'))
        .thenAnswer((_) async => const Right(detail));

    final useCase = GetHighlightDetailUseCase(repo);
    final result = await useCase('E9-NRl_DmJM');

    expect(result, const Right<Failure, HighlightDetailEntity>(detail));
  });

  testWidgets('VideoHighlightCard displays game badge, league and title', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(Brightness.light),
        home: Scaffold(
          body: VideoHighlightCard(
            video: sampleVideo,
            onTap: () {},
          ),
        ),
      ),
    );

    expect(find.text('VALORANT'), findsOneWidget);
    expect(find.text('VCT Global'), findsOneWidget);
    expect(find.text('25 Peak VALORANT Plays from VCT 2026'), findsOneWidget);
  });
}
