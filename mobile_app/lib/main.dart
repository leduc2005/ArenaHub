import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'core/data/arena_api.dart';
import 'core/presentation/ui.dart';
import 'features/account/account.dart';
import 'features/highlights/highlights.dart';
import 'features/matches/matches.dart';
import 'features/news/news.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final store = ArenaStore(await Hive.openBox<dynamic>('arena'));
  runApp(ChangeNotifierProvider.value(value: store, child: const ArenaHub()));
  unawaited(store.restore());
}

ThemeData arenaTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: arenaRed,
        brightness: brightness,
      ).copyWith(
        primary: dark ? const Color(0xffff8a98) : arenaRed,
        onPrimary: dark ? const Color(0xff490013) : Colors.white,
        surface: dark ? slate : Colors.white,
        onSurface: dark ? const Color(0xfff8fafc) : const Color(0xff19191d),
        onSurfaceVariant: dark
            ? const Color(0xffa5b4c7)
            : const Color(0xff66636b),
        secondaryContainer: dark ? const Color(0xff481e28) : arenaTint,
        onSecondaryContainer: dark ? const Color(0xffffa1ad) : arenaRed,
      );
  final base = ThemeData(colorScheme: colors, useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: colors.surface,
    textTheme: GoogleFonts.beVietnamProTextTheme(base.textTheme).copyWith(
      titleLarge: GoogleFonts.beVietnamPro(
        fontSize: 19,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.beVietnamPro(
        fontSize: 21,
        fontWeight: FontWeight.w800,
        color: colors.onSurface,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? surface : Colors.white,
      surfaceTintColor: Colors.transparent,
      height: 64,
      indicatorColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith(
        (state) => IconThemeData(
          color: state.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (state) => TextStyle(
          color: state.contains(WidgetState.selected)
              ? colors.primary
              : colors.onSurfaceVariant,
          fontWeight: state.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          fontSize: 12,
        ),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      side: BorderSide.none,
      backgroundColor: dark ? const Color(0xff263449) : const Color(0xfff5f4f6),
      selectedColor: colors.secondaryContainer,
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? surface : Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}

class ArenaHub extends StatelessWidget {
  const ArenaHub({super.key});
  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArenaStore>();
    return MaterialApp(
      title: 'ArenaHub',
      debugShowCheckedModeBanner: false,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: arenaTheme(Brightness.light),
      darkTheme: arenaTheme(Brightness.dark),
      themeMode: store.theme == 'dark' ? ThemeMode.dark : ThemeMode.light,
      home: store.onboarded ? const ArenaShell() : const PreferencesPage(),
    );
  }
}

class ArenaShell extends StatefulWidget {
  const ArenaShell({super.key});
  @override
  State<ArenaShell> createState() => _ArenaShellState();
}

class _ArenaShellState extends State<ArenaShell> {
  int index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const Padding(
        padding: EdgeInsets.only(left: 12),
        child: ArenaMark(),
      ),
      leadingWidth: 50,
      titleSpacing: 0,
      title: Text(['ArenaHub', 'Lịch & Tỷ số', 'Highlights', 'Cá nhân'][index]),
      actions: [
        if (index == 0) ...[
          IconButton(
            tooltip: 'Tìm kiếm',
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => Scaffold(
                  appBar: AppBar(title: const Text('Tìm kiếm')),
                  body: const _Content(child: NewsPage(search: true)),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Cá nhân',
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => setState(() => index = 3),
          ),
        ],
        const SizedBox(width: 6),
      ],
    ),
    body: _Content(
      child: IndexedStack(
        index: index,
        children: [
          const NewsPage(),
          MatchPage(active: index == 1),
          const HighlightsPage(),
          const _ProfilePage(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (value) => setState(() => index = value),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.newspaper_outlined),
          selectedIcon: Icon(Icons.newspaper),
          label: 'Tin tức',
        ),
        NavigationDestination(
          icon: Icon(Icons.scoreboard_outlined),
          selectedIcon: Icon(Icons.scoreboard),
          label: 'Trận đấu',
        ),
        NavigationDestination(
          icon: Icon(Icons.play_circle_outline),
          selectedIcon: Icon(Icons.play_circle),
          label: 'Highlights',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Cá nhân',
        ),
      ],
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 720),
      child: child,
    ),
  );
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage();
  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArenaStore>();
    final user = store.user;
    final title = Theme.of(context).textTheme.titleLarge;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 24,
                    child: Icon(Icons.person_outline),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null
                              ? 'Chế độ khách'
                              : '${user['displayName']}',
                          style: title,
                        ),
                        if (user != null)
                          Text(
                            '${user['email']}',
                            style: TextStyle(color: muted(context)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              if (user == null) ...[
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => showAuth(context),
                  child: const Text('Đăng nhập / Tạo tài khoản'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const PreferencesPage(editing: true),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.favorite_outline,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Đội yêu thích',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      store.teams.isEmpty
                          ? 'Chọn đội bạn muốn theo dõi'
                          : store.teams.join(' · '),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('Bài báo đã lưu', style: title),
        const SizedBox(height: 10),
        if (store.bookmarks.isEmpty)
          const EmptyPanel(
            'Chưa có bài viết đã lưu.',
            icon: Icons.bookmark_border,
          ),
        for (final item in store.bookmarks)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Dismissible(
              key: ValueKey(item['id']),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete_outline),
              ),
              confirmDismiss: (_) async {
                await store.toggleBookmark(item);
                return false;
              },
              child: ArticleTile(item),
            ),
          ),
        const SizedBox(height: 22),
        Text('Giao diện', style: title),
        const SizedBox(height: 10),
        Panel(
          child: Chips(
            labels: const ['Tối', 'Sáng'],
            value: store.theme == 'dark' ? 'Tối' : 'Sáng',
            onChanged: (value) => store.changeTheme(
              value == 'Tối' ? 'dark' : 'light',
            ),
          ),
        ),
        if (user != null)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: OutlinedButton.icon(
              onPressed: () => store.logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
            ),
          ),
      ],
    );
  }
}
