import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:html/parser.dart' as html;
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/data/arena_api.dart';
import '../../core/presentation/ui.dart';
import '../account/account.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key, this.search = false});
  final bool search;
  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final search = TextEditingController();
  final carousel = PageController();
  Timer? debounce;
  String category = 'Tất cả';
  List<Json> items = [];
  int sequence = 0;
  int page = 1;
  int heroIndex = 0;
  bool loading = true;
  bool failed = false;
  bool more = false;

  @override
  void initState() {
    super.initState();
    if (!widget.search) {
      unawaited(load());
    } else {
      loading = false;
    }
  }

  @override
  void dispose() {
    debounce?.cancel();
    carousel.dispose();
    search.dispose();
    super.dispose();
  }

  Future<void> load({bool append = false}) async {
    if (!mounted) return;
    final store = context.read<ArenaStore>();
    final run = ++sequence;
    final wanted = append ? page + 1 : 1;
    final query = {
      'page': '$wanted',
      if (category == 'Bóng đá') 'category': 'Football',
      if (category == 'Esports') 'category': 'Esports',
      if (category == 'Đội yêu thích') 'teams': store.teams.join(','),
      if (search.text.trim().isNotEmpty) 'search': search.text.trim(),
    };
    final cached = store.cached('/news', query);
    setState(() {
      loading = true;
      failed = false;
      if (!append) {
        items = objects(cached?['items']);
        more = false;
        heroIndex = 0;
        if (carousel.hasClients) carousel.jumpToPage(0);
      }
    });
    if (category == 'Đội yêu thích' && store.teams.isEmpty) {
      setState(() => loading = false);
      return;
    }
    try {
      final result = await store.request('/news', query: query, cache: true);
      if (!mounted || run != sequence) return;
      setState(() {
        final incoming = objects(result['items']);
        items = append
            ? [
                ...items,
                ...incoming.where(
                  (row) => !items.any((item) => item['id'] == row['id']),
                ),
              ]
            : incoming;
        page = wanted;
        more = result['hasMore'] == true;
      });
    } catch (_) {
      if (mounted && run == sequence) setState(() => failed = true);
    } finally {
      if (mounted && run == sequence) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final heroes = category == 'Tất cả' && !widget.search
        ? items.where((item) => item['featured'] == true).take(3).toList()
        : <Json>[];
    return Column(
      children: [
        if (widget.search)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              autofocus: true,
              controller: search,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Tìm kiếm bài viết',
              ),
              onChanged: (_) {
                debounce?.cancel();
                debounce = Timer(const Duration(milliseconds: 300), load);
              },
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              children: [
                if (heroes.isNotEmpty) ...[
                  Text(
                    'Tin tiêu điểm',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) => SizedBox(
                      height:
                          constraints.maxWidth * 9 / 16 +
                          MediaQuery.textScalerOf(context).scale(90) +
                          12,
                      child: PageView(
                        controller: carousel,
                        onPageChanged: (value) =>
                            setState(() => heroIndex = value),
                        children: [for (final item in heroes) _HeroCard(item)],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < heroes.length; i++)
                        Semantics(
                          label: 'Tin tiêu điểm ${i + 1}',
                          child: InkWell(
                            onTap: () => carousel.animateToPage(
                              i,
                              duration: const Duration(milliseconds: 240),
                              curve: Curves.easeOut,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: i == heroIndex ? 22 : 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: i == heroIndex
                                      ? Theme.of(context).colorScheme.primary
                                      : muted(context),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                if (!widget.search) ...[
                  Chips(
                    labels: const [
                      'Tất cả',
                      'Bóng đá',
                      'Esports',
                      'Đội yêu thích',
                    ],
                    value: category,
                    onChanged: (value) {
                      category = value;
                      load();
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tin mới nhất',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                ],
                if (failed)
                  EmptyPanel(
                    items.isEmpty
                        ? 'Không thể tải tin tức.'
                        : 'Đang xem dữ liệu đã lưu.',
                    retry: load,
                    icon: Icons.cloud_off_outlined,
                  ),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  ),
                if (items.isEmpty && !failed && !loading)
                  EmptyPanel(
                    widget.search && search.text.isEmpty
                        ? 'Nhập tiêu đề hoặc từ khóa để tìm tin.'
                        : 'Chưa có bài viết phù hợp.',
                  ),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ArticleTile(item, onReturn: load),
                  ),
                if (more)
                  OutlinedButton(
                    onPressed: loading ? null : () => load(append: true),
                    child: const Text('Xem thêm tin'),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

void openArticle(BuildContext context, Json item, [VoidCallback? onReturn]) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => ReaderPage(item)))
      .then((_) => onReturn?.call());
}

class _HeroCard extends StatelessWidget {
  const _HeroCard(this.item);
  final Json item;
  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    onTap: () => openArticle(context, item),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ArenaImage(
              item['thumbnailUrl'],
              esports: item['category'] == 'Esports',
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 12, left: 2, right: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryLabel(item['category']),
              const SizedBox(height: 8),
              Text(
                '${item['title']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 21,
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

class ArticleTile extends StatelessWidget {
  const ArticleTile(this.item, {super.key, this.onReturn});
  final Json item;
  final VoidCallback? onReturn;
  @override
  Widget build(BuildContext context) => Panel(
    padding: const EdgeInsets.all(10),
    onTap: () => openArticle(context, item, onReturn),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 84,
            height: 84,
            child: ArenaImage(
              item['thumbnailUrl'],
              esports: item['category'] == 'Esports',
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CategoryLabel(item['category']),
              const SizedBox(height: 4),
              Text(
                '${item['title']}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if ((item['sourceUrl'], item['sourceName']) case (
                    String _,
                    final String sourceName,
                  ))
                    Text(
                      sourceName,
                      style: TextStyle(
                        fontSize: 12,
                        color: muted(context),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  Text(
                    '${item['readingTimeMinutes'] ?? 1} phút đọc',
                    style: TextStyle(fontSize: 12, color: muted(context)),
                  ),
                  Icon(
                    Icons.chat_bubble_outline,
                    size: 12,
                    color: muted(context),
                  ),
                  Text(
                    '${item['commentCount'] ?? 0}',
                    style: TextStyle(fontSize: 12, color: muted(context)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ReaderPage extends StatefulWidget {
  const ReaderPage(this.initial, {super.key});
  final Json initial;
  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final comment = TextEditingController();
  late Json article = widget.initial;
  late final String path =
      '/news/${Uri.encodeComponent('${widget.initial['id']}')}';
  List<Json> comments = [];
  int count = 0;
  double size = 18;
  String tone = 'light';
  bool sending = false;
  bool commentsError = false;
  bool commentsLoading = true;

  @override
  void initState() {
    super.initState();
    final store = context.read<ArenaStore>();
    article = store.cached(path) ?? widget.initial;
    final cached = store.cached('$path/comments');
    comments = objects(cached?['items']);
    count = (cached?['count'] as int?) ?? 0;
    unawaited(
      store
          .request(path, cache: true)
          .then<void>((value) {
            if (mounted) setState(() => article = value);
          })
          .catchError((Object _) {}),
    );
    unawaited(refreshComments());
  }

  Future<void> refreshComments() async {
    try {
      final result = await context.read<ArenaStore>().request(
        '$path/comments',
        cache: true,
      );
      if (mounted) {
        setState(() {
          comments = objects(result['items']);
          count = result['count'] as int;
          commentsError = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => commentsError = true);
    } finally {
      if (mounted) setState(() => commentsLoading = false);
    }
  }

  Future<void> send() async {
    if (comment.text.trim().isEmpty) return;
    final store = context.read<ArenaStore>();
    setState(() => sending = true);
    try {
      await store.request(
        '$path/comments',
        method: 'POST',
        data: {'content': comment.text},
      );
      if (!mounted) return;
      comment.clear();
      await refreshComments();
    } catch (error) {
      if (!mounted) return;
      if (error is DioException && error.response?.statusCode == 401) {
        await store.logout();
        if (mounted) await showAuth(context);
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorMessage(error))));
      }
    } finally {
      if (mounted) setState(() => sending = false);
    }
  }

  @override
  void dispose() {
    comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ArenaStore>();
    final saved = store.saved(article['id']);
    final (background, foreground) = switch (tone) {
      'light' => (Colors.white, surface),
      'dark' => (const Color(0xff1c1917), const Color(0xffd6c7a1)),
      _ => (const Color(0xfff4ecd8), const Color(0xff5b4636)),
    };
    final content = article['contentHtml'] as String? ?? '';
    final fragment = html.parseFragment(content);
    final paragraphs = fragment
        .querySelectorAll('p')
        .map((node) => node.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    final bodyText = paragraphs.isNotEmpty
        ? paragraphs.join('\n\n')
        : (fragment.text?.trim().isNotEmpty == true
              ? fragment.text!
              : '${article['summary'] ?? ''}');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đọc bài'),
        actions: [
          TextButton(
            onPressed: size <= 15 ? null : () => setState(() => size--),
            child: const Text('A−'),
          ),
          TextButton(
            onPressed: size >= 26 ? null : () => setState(() => size++),
            child: const Text('A+'),
          ),
          PopupMenuButton<String>(
            tooltip: 'Màu nền đọc',
            icon: const Icon(Icons.palette_outlined),
            onSelected: (value) => setState(() => tone = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'light', child: Text('Sáng')),
              PopupMenuItem(value: 'sepia', child: Text('Sepia')),
              PopupMenuItem(value: 'dark', child: Text('Tối')),
            ],
          ),
          IconButton(
            tooltip: saved ? 'Bỏ lưu bài' : 'Lưu bài',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: () => store.toggleBookmark(article),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            children: [
              ColoredBox(
                color: background,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AspectRatio(
                      aspectRatio: 16 / 9,
                      child: ArenaImage(
                        article['thumbnailUrl'],
                        esports: article['category'] == 'Esports',
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CategoryLabel(article['category']),
                          const SizedBox(height: 12),
                          Text(
                            '${article['title']}',
                            style: GoogleFonts.lora(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              color: foreground,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${article['sourceName'] ?? 'ArenaHub'}  ·  ${arenaTime(article['publishedAt'])}',
                            style: TextStyle(color: foreground, fontSize: 13),
                          ),
                          const SizedBox(height: 16),
                          SelectableText(
                            bodyText,
                            style: GoogleFonts.lora(
                              fontSize: size,
                              height: 1.6,
                              color: foreground,
                            ),
                          ),
                          if (article['sourceUrl'] case final String url)
                            OutlinedButton(
                              onPressed: () async {
                                final uri = Uri.tryParse(url);
                                if (uri == null ||
                                    !await launchUrl(
                                      uri,
                                      mode: LaunchMode.externalApplication,
                                    )) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Không mở được nguồn bài viết.',
                                        ),
                                      ),
                                    );
                                  }
                                }
                              },
                              child: const Text('Đọc tại nguồn'),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bình luận độc giả ($count)',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    if (store.user == null)
                      OutlinedButton.icon(
                        onPressed: () => showAuth(context),
                        icon: const Icon(Icons.login),
                        label: const Text('Đăng nhập để bình luận'),
                      )
                    else ...[
                      TextField(
                        controller: comment,
                        maxLength: 300,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          hintText: 'Viết bình luận…',
                        ),
                      ),
                      FilledButton(
                        onPressed: sending ? null : send,
                        child: Text(sending ? 'Đang gửi…' : 'Gửi bình luận'),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (commentsLoading) const LinearProgressIndicator(),
                    if (commentsError)
                      EmptyPanel(
                        'Không thể làm mới bình luận.',
                        retry: refreshComments,
                      ),
                    if (!commentsLoading && !commentsError && comments.isEmpty)
                      const Text('Chưa có bình luận.'),
                    for (final row in comments)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Panel(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${row['displayName']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text('${row['content']}'),
                              Text(
                                arenaTime(row['createdAt']),
                                style: TextStyle(
                                  color: muted(context),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
