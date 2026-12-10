import 'package:arenahub/core/error/exceptions.dart';
import 'package:arenahub/core/error/failures.dart';
import 'package:arenahub/core/network/network_info.dart';
import 'package:arenahub/features/news/data/datasources/news_local_datasource.dart';
import 'package:arenahub/features/news/data/datasources/news_remote_datasource.dart';
import 'package:arenahub/features/news/data/models/article_model.dart';
import 'package:arenahub/features/news/data/repositories/news_repository_impl.dart';
import 'package:arenahub/features/news/domain/entities/article_entity.dart';
import 'package:arenahub/features/news/domain/usecases/news_usecases.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockNewsRemoteDataSource extends Mock implements NewsRemoteDataSource {}

class MockNewsLocalDataSource extends Mock implements NewsLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late MockNewsRemoteDataSource remote;
  late MockNewsLocalDataSource local;
  late MockNetworkInfo networkInfo;
  late NewsRepositoryImpl repository;

  const sampleArticle = ArticleModel(
    id: 'demo-news-3',
    title: 'Paper Rex trở lại VCT Pacific',
    summary: 'Lối chơi tốc độ tạo khác biệt.',
    category: 'Esports',
    game: 'Valorant',
    region: 'INTL',
  );
  const samplePage = NewsPageEntity(
    items: [sampleArticle],
    page: 1,
    hasMore: false,
  );

  setUp(() {
    remote = MockNewsRemoteDataSource();
    local = MockNewsLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = NewsRepositoryImpl(
      remote: remote,
      local: local,
      networkInfo: networkInfo,
    );
  });

  test('GetNewsUseCase forwards category, region, and game filters and caches response', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);
    when(
      () => remote.getNews(
        category: 'Esports',
        region: 'INTL',
        game: 'Valorant',
        search: '',
        teams: const [],
        page: 1,
      ),
    ).thenAnswer((_) async => samplePage);
    when(() => local.cacheNews(any(), samplePage)).thenAnswer((_) async {});

    final useCase = GetNewsUseCase(repository);
    final result = await useCase(
      const GetNewsParams(
        category: 'Esports',
        region: 'INTL',
        game: 'Valorant',
      ),
    );

    expect(result, const Right<Failure, NewsPageEntity>(samplePage));
    verify(() => local.cacheNews(any(), samplePage)).called(1);
  });

  test('NewsRepositoryImpl returns OfflineFailure when disconnected', () async {
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final useCase = GetNewsUseCase(repository);
    final result = await useCase(const GetNewsParams());

    expect(result.isLeft(), isTrue);
    result.fold(
      (failure) => expect(failure, isA<OfflineFailure>()),
      (_) => fail('Expected OfflineFailure'),
    );
    verifyZeroInteractions(remote);
  });

  test('PostArticleCommentUseCase maps AuthException to AuthFailure', () async {
    when(
      () => remote.postComment(articleId: 'demo-news-3', content: 'Hay quá!'),
    ).thenThrow(const AuthException('Vui lòng đăng nhập lại.'));

    final useCase = PostArticleCommentUseCase(repository);
    final result = await useCase(
      const PostArticleCommentParams(
        articleId: 'demo-news-3',
        content: 'Hay quá!',
      ),
    );

    expect(
      result,
      const Left<Failure, ArticleCommentEntity>(
        AuthFailure('Vui lòng đăng nhập lại.'),
      ),
    );
  });
}
