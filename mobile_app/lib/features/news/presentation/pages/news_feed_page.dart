import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../auth_profile/presentation/providers/auth_provider.dart';
import '../../domain/entities/article_entity.dart';
import '../providers/news_provider.dart';
import '../widgets/article_tile.dart';

class NewsFeedPage extends StatefulWidget {
  const NewsFeedPage({super.key});

  @override
  State<NewsFeedPage> createState() => _NewsFeedPageState();
}

class _NewsFeedPageState extends State<NewsFeedPage> {
  final _carousel = PageController();
  int _heroIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final teams = context.read<AuthProvider>().favoriteTeams;
      unawaited(context.read<NewsProvider>().loadNews(favoriteTeams: teams));
    });
  }

  @override
  void dispose() {
    _carousel.dispose();
    super.dispose();
  }

  Future<void> _reload() {
    final teams = context.read<AuthProvider>().favoriteTeams;
    return context.read<NewsProvider>().loadNews(favoriteTeams: teams);
  }

  @override
  Widget build(BuildContext context) {
    final news = context.watch<NewsProvider>();
    final teams = context.watch<AuthProvider>().favoriteTeams;
    final heroes = news.heroArticles;

    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (news.offline || (news.error != null && news.items.isNotEmpty))
            OfflineBanner(
              message: news.offline
                  ? 'Đang xem dữ liệu đã lưu (Ngoại tuyến).'
                  : news.error!,
              onRetry: _reload,
            ),
          if (heroes.isNotEmpty) ...[
            Text(
              'Tin tiêu điểm',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: constraints.maxWidth * 9 / 16 +
                    MediaQuery.textScalerOf(context).scale(92) +
                    14,
                child: PageView(
                  controller: _carousel,
                  onPageChanged: (value) => setState(() => _heroIndex = value),
                  children: [
                    for (final item in heroes)
                      _HeroNewsCard(article: item, onReturn: _reload),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < heroes.length; i++)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _carousel.animateToPage(
                      i,
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOut,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: i == _heroIndex ? 22 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: i == _heroIndex
                              ? Theme.of(context).colorScheme.primary
                              : mutedColor(context),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          Chips(
            labels: const ['Tất cả', 'Bóng đá', 'Esports', 'Đội yêu thích'],
            value: news.selectedCategory,
            onChanged: (value) {
              setState(() => _heroIndex = 0);
              if (_carousel.hasClients) _carousel.jumpToPage(0);
              unawaited(news.selectCategory(value, favoriteTeams: teams));
            },
          ),
          if (news.selectedCategory == 'Esports') ...[
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Chips(
                labels: NewsProvider.esportsGameLabels,
                value: news.selectedGame,
                onChanged: (value) =>
                    unawaited(news.selectGame(value, favoriteTeams: teams)),
              ),
            ),
          ],
          if (news.selectedCategory != 'Đội yêu thích') ...[
            const SizedBox(height: 8),
            Chips(
              labels: NewsProvider.regionLabels,
              value: news.selectedRegion,
              onChanged: (value) =>
                  unawaited(news.selectRegion(value, favoriteTeams: teams)),
            ),
          ],
          const SizedBox(height: 14),
          Text(
            'Tin mới nhất',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          if (news.loading && news.items.isEmpty)
            const ShimmerCardList(count: 4, height: 104),
          if (news.error != null && news.items.isEmpty && !news.loading)
            EmptyPanel(
              news.error!,
              retry: _reload,
              icon: Icons.cloud_off_outlined,
            ),
          if (!news.loading && news.error == null && news.items.isEmpty)
            EmptyPanel(
              news.selectedCategory == 'Đội yêu thích' && teams.isEmpty
                  ? 'Bạn chưa chọn đội yêu thích. Vào Cá nhân → Sở thích để thêm đội.'
                  : 'Chưa có bài viết phù hợp cho bộ lọc này.',
            ),
          for (final item in news.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ArticleTile(article: item, onReturn: _reload),
            ),
          if (news.hasMore)
            OutlinedButton(
              onPressed: news.loading
                  ? null
                  : () => news.loadNews(append: true, favoriteTeams: teams),
              child: const Text('Xem thêm tin'),
            ),
        ],
      ),
    );
  }
}

class _HeroNewsCard extends StatelessWidget {
  const _HeroNewsCard({required this.article, required this.onReturn});
  final ArticleEntity article;
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => Panel(
        padding: EdgeInsets.zero,
        onTap: () async {
          await context.push(
            '/article/${Uri.encodeComponent(article.id)}',
            extra: article,
          );
          onReturn();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: ArenaImage(
                  article.thumbnailUrl,
                  esports: article.category == 'Esports',
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    children: [
                      CategoryLabel(article.category, game: article.game),
                      RegionBadge(article.region),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    article.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 19,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
