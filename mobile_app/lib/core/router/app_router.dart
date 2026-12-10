import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth_profile/presentation/pages/onboarding_page.dart';
import '../../features/auth_profile/presentation/pages/profile_page.dart';
import '../../features/auth_profile/presentation/pages/splash_page.dart';
import '../../features/highlights/domain/entities/video_highlight_entity.dart';
import '../../features/highlights/presentation/pages/video_highlight_player_page.dart';
import '../../features/highlights/presentation/pages/video_highlights_page.dart';
import '../../features/match_center/domain/entities/match_entity.dart';
import '../../features/match_center/presentation/pages/live_match_detail_page.dart';
import '../../features/match_center/presentation/pages/match_center_page.dart';
import '../../features/match_center/presentation/pages/standings_page.dart';
import '../../features/match_center/presentation/pages/team_detail_page.dart';
import '../../features/news/domain/entities/article_entity.dart';
import '../../features/news/presentation/pages/article_reader_page.dart';
import '../../features/news/presentation/pages/news_feed_page.dart';
import '../../features/news/presentation/pages/news_search_page.dart';
import '../../features/notifications/presentation/pages/notification_settings_page.dart';
import 'main_scaffold.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createAppRouter() => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(
      path: '/preferences',
      builder: (_, _) => const OnboardingPage(editing: true),
    ),
    GoRoute(
      path: '/search',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const NewsSearchPage(),
    ),
    GoRoute(
      path: '/article/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => ArticleReaderPage(
        articleId: Uri.decodeComponent(state.pathParameters['id'] ?? ''),
        initial: state.extra is ArticleEntity
            ? state.extra as ArticleEntity
            : null,
      ),
    ),
    GoRoute(
      path: '/video/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => VideoHighlightPlayerPage(
        videoId: Uri.decodeComponent(state.pathParameters['id'] ?? ''),
        initial: state.extra is VideoHighlightEntity
            ? state.extra as VideoHighlightEntity
            : null,
      ),
    ),
    GoRoute(
      path: '/match/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => LiveMatchDetailPage(
        matchId: Uri.decodeComponent(state.pathParameters['id'] ?? ''),
        initial: state.extra is MatchEntity ? state.extra as MatchEntity : null,
      ),
    ),
    GoRoute(
      path: '/notification-settings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, _) => const NotificationSettingsPage(),
    ),
    GoRoute(
      path: '/standings',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => StandingsPage(
        initialLeague: state.uri.queryParameters['league'] ?? 'eng.1',
      ),
    ),
    GoRoute(
      path: '/team/:league/:id',
      parentNavigatorKey: rootNavigatorKey,
      builder: (_, state) => TeamDetailPage(
        league: Uri.decodeComponent(state.pathParameters['league'] ?? ''),
        teamId: Uri.decodeComponent(state.pathParameters['id'] ?? ''),
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) =>
          MainScaffold(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/news', builder: (_, _) => const NewsFeedPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/highlights',
              builder: (_, _) => const VideoHighlightsPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/matches',
              builder: (_, _) => const MatchCenterPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/profile', builder: (_, _) => const ProfilePage()),
          ],
        ),
      ],
    ),
  ],
);
