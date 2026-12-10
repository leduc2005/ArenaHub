import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/shared_widgets.dart';

class MainScaffold extends StatelessWidget {
  const MainScaffold({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _titles = [
    'ArenaHub',
    'Video Highlights',
    'Lịch & Tỷ số',
    'Cá nhân',
  ];

  @override
  Widget build(BuildContext context) {
    final index = navigationShell.currentIndex;
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.only(left: 12),
          child: ArenaMark(),
        ),
        leadingWidth: 50,
        titleSpacing: 4,
        title: Text(_titles[index]),
        actions: [
          if (index == 0) ...[
            IconButton(
              tooltip: 'Tìm kiếm tin tức',
              icon: const Icon(Icons.search_rounded),
              onPressed: () => context.push('/search'),
            ),
            IconButton(
              tooltip: 'Hồ sơ cá nhân',
              icon: const Icon(Icons.account_circle_outlined),
              onPressed: () => navigationShell.goBranch(3),
            ),
          ],
          const SizedBox(width: 6),
        ],
      ),
      body: ResponsiveContent(child: navigationShell),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (branch) => navigationShell.goBranch(
          branch,
          initialLocation: branch == index,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.newspaper_outlined),
            selectedIcon: Icon(Icons.newspaper_rounded),
            label: 'Tin tức',
          ),
          NavigationDestination(
            icon: Icon(Icons.play_circle_outline_rounded),
            selectedIcon: Icon(Icons.play_circle_rounded),
            label: 'Highlights',
          ),
          NavigationDestination(
            icon: Icon(Icons.scoreboard_outlined),
            selectedIcon: Icon(Icons.scoreboard_rounded),
            label: 'Trận đấu',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Cá nhân',
          ),
        ],
      ),
    );
  }
}
