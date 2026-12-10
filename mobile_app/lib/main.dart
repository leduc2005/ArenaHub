import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth_profile/presentation/providers/auth_provider.dart';
import 'features/highlights/presentation/providers/highlight_provider.dart';
import 'features/match_center/presentation/providers/match_provider.dart';
import 'features/news/presentation/providers/news_provider.dart';
import 'features/notifications/data/local_notification_service.dart';
import 'features/notifications/presentation/providers/notification_provider.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => sl<NewsProvider>()),
        ChangeNotifierProvider(create: (_) => sl<HighlightProvider>()),
        ChangeNotifierProvider(create: (_) => sl<MatchProvider>()),
        ChangeNotifierProvider(create: (_) => sl<NotificationProvider>()),
      ],
      child: const ArenaHubApp(),
    ),
  );
}

class ArenaHubApp extends StatefulWidget {
  const ArenaHubApp({super.key});

  @override
  State<ArenaHubApp> createState() => _ArenaHubAppState();
}

class _ArenaHubAppState extends State<ArenaHubApp> {
  late final GoRouter _router = createAppRouter();
  StreamSubscription<String>? _notificationSubscription;

  @override
  void initState() {
    super.initState();
    _notificationSubscription = sl<LocalNotificationService>().openedRoutes
        .listen(_router.go);
    final pendingRoute = sl<LocalNotificationService>().takePendingRoute();
    if (pendingRoute != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _router.go(pendingRoute),
      );
    }
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = context.select<AuthProvider, ThemeMode>(
      (auth) => auth.themeMode,
    );
    return MaterialApp.router(
      title: 'ArenaHub',
      debugShowCheckedModeBanner: false,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.build(Brightness.light),
      darkTheme: AppTheme.build(Brightness.dark),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}
