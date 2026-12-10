import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';

import 'core/lifecycle/app_lifecycle_observer.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';
import 'core/network/socket_service.dart';
import 'core/storage/hive_service.dart';
import 'features/auth_profile/data/datasources/auth_local_datasource.dart';
import 'features/auth_profile/data/datasources/auth_remote_datasource.dart';
import 'features/auth_profile/data/repositories/auth_repository_impl.dart';
import 'features/auth_profile/domain/repositories/auth_repository.dart';
import 'features/auth_profile/domain/usecases/auth_usecases.dart';
import 'features/auth_profile/presentation/providers/auth_provider.dart';
import 'features/highlights/data/datasources/highlight_local_datasource.dart';
import 'features/highlights/data/datasources/highlight_remote_datasource.dart';
import 'features/highlights/data/repositories/highlight_repository_impl.dart';
import 'features/highlights/domain/repositories/highlight_repository.dart';
import 'features/highlights/domain/usecases/highlight_usecases.dart';
import 'features/highlights/presentation/providers/highlight_provider.dart';
import 'features/match_center/data/datasources/match_local_datasource.dart';
import 'features/match_center/data/datasources/match_remote_datasource.dart';
import 'features/match_center/data/datasources/standings_remote_datasource.dart';
import 'features/match_center/data/repositories/match_repository_impl.dart';
import 'features/match_center/domain/repositories/match_repository.dart';
import 'features/match_center/domain/usecases/match_usecases.dart';
import 'features/match_center/presentation/providers/live_match_provider.dart';
import 'features/match_center/presentation/providers/match_provider.dart';
import 'features/match_center/presentation/providers/standings_provider.dart';
import 'features/news/data/datasources/news_local_datasource.dart';
import 'features/news/data/datasources/news_remote_datasource.dart';
import 'features/news/data/repositories/news_repository_impl.dart';
import 'features/news/domain/repositories/news_repository.dart';
import 'features/news/domain/usecases/news_usecases.dart';
import 'features/news/presentation/providers/article_detail_provider.dart';
import 'features/news/presentation/providers/news_provider.dart';
import 'features/notifications/data/local_notification_service.dart';
import 'features/notifications/data/push_messaging_service.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // Core services
  final hiveService = await HiveService.init();
  final lifecycleObserver = AppLifecycleObserver()..attach();

  sl
    ..registerSingleton<HiveService>(hiveService)
    ..registerSingleton<AppLifecycleObserver>(lifecycleObserver)
    ..registerLazySingleton<Connectivity>(Connectivity.new)
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()))
    ..registerLazySingleton<DioClient>(() => DioClient(sl()))
    ..registerLazySingleton<SocketService>(() => SocketService(sl()));

  final localNotifications = LocalNotificationService();
  await localNotifications.initialize();
  sl
    ..registerSingleton<LocalNotificationService>(localNotifications)
    ..registerSingleton<PushMessagingService>(
      PushMessagingService(sl(), localNotifications),
    )
    ..registerFactory(() => NotificationProvider(sl(), sl(), sl(), sl()));
  await sl<PushMessagingService>().initialize();

  _initAuthFeature();
  _initNewsFeature();
  _initHighlightsFeature();
  _initMatchCenterFeature();
}

void _initAuthFeature() {
  sl
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(remote: sl(), local: sl()),
    )
    ..registerLazySingleton(() => LoginUseCase(sl()))
    ..registerLazySingleton(() => RegisterUseCase(sl()))
    ..registerLazySingleton(() => RestoreSessionUseCase(sl()))
    ..registerLazySingleton(() => UpdatePreferencesUseCase(sl()))
    ..registerFactory(
      () => AuthProvider(
        repository: sl(),
        loginUseCase: sl(),
        registerUseCase: sl(),
        restoreSessionUseCase: sl(),
        updatePreferencesUseCase: sl(),
      ),
    );
}

void _initNewsFeature() {
  sl
    ..registerLazySingleton<NewsRemoteDataSource>(
      () => NewsRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<NewsLocalDataSource>(
      () => NewsLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<NewsRepository>(
      () => NewsRepositoryImpl(remote: sl(), local: sl(), networkInfo: sl()),
    )
    ..registerLazySingleton(() => GetNewsUseCase(sl()))
    ..registerLazySingleton(() => GetArticleDetailUseCase(sl()))
    ..registerLazySingleton(() => GetArticleCommentsUseCase(sl()))
    ..registerLazySingleton(() => PostArticleCommentUseCase(sl()))
    ..registerFactory(
      () => NewsProvider(repository: sl(), getNewsUseCase: sl()),
    )
    ..registerFactory(
      () => ArticleDetailProvider(
        repository: sl(),
        getArticleDetailUseCase: sl(),
        getArticleCommentsUseCase: sl(),
        postArticleCommentUseCase: sl(),
      ),
    );
}

void _initHighlightsFeature() {
  sl
    ..registerLazySingleton<HighlightRemoteDataSource>(
      () => HighlightRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<HighlightLocalDataSource>(
      () => HighlightLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<HighlightRepository>(
      () =>
          HighlightRepositoryImpl(remote: sl(), local: sl(), networkInfo: sl()),
    )
    ..registerLazySingleton(() => GetHighlightsUseCase(sl()))
    ..registerLazySingleton(() => GetHighlightDetailUseCase(sl()))
    ..registerFactory(
      () => HighlightProvider(
        repository: sl(),
        getHighlightsUseCase: sl(),
        getHighlightDetailUseCase: sl(),
      ),
    );
}

void _initMatchCenterFeature() {
  sl
    ..registerLazySingleton(() => StandingsRemoteDataSource(sl()))
    ..registerLazySingleton<MatchRemoteDataSource>(
      () => MatchRemoteDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MatchLocalDataSource>(
      () => MatchLocalDataSourceImpl(sl()),
    )
    ..registerLazySingleton<MatchRepository>(
      () => MatchRepositoryImpl(remote: sl(), local: sl(), networkInfo: sl()),
    )
    ..registerLazySingleton(() => GetMatchesUseCase(sl()))
    ..registerLazySingleton(() => GetMatchDetailUseCase(sl()))
    ..registerLazySingleton(() => SimulateMatchEventUseCase(sl()))
    ..registerLazySingleton(() => GetMatchCommentsUseCase(sl()))
    ..registerLazySingleton(() => PostMatchCommentUseCase(sl()))
    ..registerFactory(
      () => MatchProvider(repository: sl(), getMatchesUseCase: sl()),
    )
    ..registerFactory(() => StandingsProvider(sl()))
    ..registerFactory(
      () => LiveMatchProvider(
        getMatchDetailUseCase: sl(),
        simulateMatchEventUseCase: sl(),
        getMatchCommentsUseCase: sl(),
        postMatchCommentUseCase: sl(),
        socketService: sl(),
        lifecycleObserver: sl(),
      ),
    );
}
