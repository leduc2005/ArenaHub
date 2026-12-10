import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../news/presentation/providers/news_provider.dart';
import '../../../news/presentation/widgets/article_tile.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_bottom_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final news = context.watch<NewsProvider>();
    final user = auth.user;
    final titleStyle = Theme.of(context).textTheme.titleLarge;

    final themeLabel = switch (auth.appThemeMode) {
      'dark' => 'Tối',
      _ => 'Sáng',
    };

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .secondaryContainer,
                    child: Icon(
                      user == null ? Icons.person_outline : Icons.person,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user == null
                              ? 'Chế độ Khách (Guest)'
                              : user.displayName,
                          style: titleStyle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user == null
                              ? 'Đăng nhập để bình luận & đồng bộ sở thích'
                              : user.email,
                          style: TextStyle(
                            color: mutedColor(context),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (user == null) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => showAuthBottomSheet(context),
                    child: const Text('Đăng nhập / Tạo tài khoản'),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          onTap: () => context.push('/notification-settings'),
          child: Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Theo dõi & thông báo',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Đội, giải đấu, bàn thắng, highlight và tin nóng',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Panel(
          onTap: () async {
            await context.push('/preferences');
            if (!context.mounted) return;
            final updatedTeams = context.read<AuthProvider>().favoriteTeams;
            if (news.selectedCategory == 'Đội yêu thích') {
              await news.loadNews(favoriteTeams: updatedTeams);
            }
          },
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
                      'Đội & Bộ môn yêu thích',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      auth.favoriteTeams.isEmpty
                          ? 'Chọn đội bóng / Esports bạn theo dõi'
                          : auth.favoriteTeams.join(' · '),
                      style: TextStyle(
                        color: mutedColor(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Bài báo đã lưu Offline (${news.bookmarks.length})',
          style: titleStyle,
        ),
        const SizedBox(height: 10),
        if (news.bookmarks.isEmpty)
          const EmptyPanel(
            'Chưa có bài viết đã lưu. Bấm biểu tượng Bookmark khi đọc báo để xem lại cả khi mất mạng.',
            icon: Icons.bookmark_border,
          ),
        for (final item in news.bookmarks)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Dismissible(
              key: ValueKey('bm-${item.id}'),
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
                await news.toggleBookmark(item);
                return false;
              },
              child: ArticleTile(article: item),
            ),
          ),
        const SizedBox(height: 22),
        Text('Giao diện ứng dụng', style: titleStyle),
        const SizedBox(height: 10),
        Panel(
          child: Chips(
            labels: const ['Sáng', 'Tối'],
            value: themeLabel,
            onChanged: (value) {
              final mode = switch (value) {
                'Tối' => 'dark',
                _ => 'light',
              };
              auth.setAppThemeMode(mode);
            },
          ),
        ),
        if (user != null)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: OutlinedButton.icon(
              onPressed: () => auth.logout(),
              icon: const Icon(Icons.logout),
              label: const Text('Đăng xuất'),
            ),
          ),
      ],
    );
  }
}
