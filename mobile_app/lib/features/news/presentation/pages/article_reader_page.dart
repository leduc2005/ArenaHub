import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:html/parser.dart' as html;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth_profile/presentation/providers/auth_provider.dart';
import '../../../auth_profile/presentation/widgets/auth_bottom_sheet.dart';
import '../../domain/entities/article_entity.dart';
import '../providers/article_detail_provider.dart';
import '../providers/news_provider.dart';

class ArticleReaderPage extends StatefulWidget {
  const ArticleReaderPage({
    super.key,
    required this.articleId,
    this.initial,
  });

  final String articleId;
  final ArticleEntity? initial;

  @override
  State<ArticleReaderPage> createState() => _ArticleReaderPageState();
}

class _ArticleReaderPageState extends State<ArticleReaderPage> {
  late final ArticleDetailProvider _detailProvider;
  final _commentController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _detailProvider = sl<ArticleDetailProvider>();
    unawaited(
      _detailProvider.load(widget.articleId, initial: widget.initial),
    );
  }

  @override
  void dispose() {
    _commentController.dispose();
    _detailProvider.dispose();
    super.dispose();
  }

  Future<void> _sendComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    final failure = await _detailProvider.postComment(widget.articleId, text);
    if (!mounted) return;
    if (failure == null) {
      _commentController.clear();
      return;
    }
    if (failure is AuthFailure) {
      await context.read<AuthProvider>().logout();
      if (mounted) await showAuthBottomSheet(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  String _extractBodyText(ArticleEntity article) {
    final raw = article.contentHtml;
    if (raw.trim().isEmpty) return article.summary;
    final fragment = html.parseFragment(raw);
    final paragraphs = fragment
        .querySelectorAll('p, li')
        .map((node) => node.text.trim())
        .where((text) => text.isNotEmpty)
        .toList();
    if (paragraphs.isNotEmpty) return paragraphs.join('\n\n');
    final plain = fragment.text?.trim() ?? '';
    return plain.isNotEmpty ? plain : article.summary;
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
        value: _detailProvider,
        child: Consumer3<ArticleDetailProvider, AuthProvider, NewsProvider>(
          builder: (context, detail, auth, news, _) {
            final article = detail.article;
            final saved =
                article != null && news.isBookmarked(article.id);
            final fontSize = auth.readerFontSize;
            final readerMode = auth.readerThemeMode;
            final (bg, fg, surfaceCard, readerBrightness) = switch (readerMode) {
              'light' => (
                  AppColors.readerLightBg,
                  AppColors.readerLightText,
                  const Color(0xFFF6F5F8),
                  Brightness.light,
                ),
              'sepia' => (
                  AppColors.readerSepiaBg,
                  AppColors.readerSepiaText,
                  const Color(0xFFECE2C8),
                  Brightness.light,
                ),
              _ => (
                  AppColors.readerDarkSepiaBg,
                  AppColors.readerDarkSepiaText,
                  const Color(0xFF292524),
                  Brightness.dark,
                ),
            };
            final baseReaderTheme = AppTheme.build(readerBrightness);
            final readerTheme = baseReaderTheme.copyWith(
              scaffoldBackgroundColor: bg,
              colorScheme: baseReaderTheme.colorScheme.copyWith(
                surface: bg,
                onSurface: fg,
                onSurfaceVariant: fg.withValues(alpha: 0.72),
              ),
              appBarTheme: baseReaderTheme.appBarTheme.copyWith(
                backgroundColor: bg,
                foregroundColor: fg,
                iconTheme: IconThemeData(color: fg),
                titleTextStyle: baseReaderTheme.appBarTheme.titleTextStyle
                    ?.copyWith(color: fg, fontSize: 18),
              ),
              inputDecorationTheme: baseReaderTheme.inputDecorationTheme.copyWith(
                fillColor: surfaceCard,
              ),
            );
            final compactFontButtonStyle = TextButton.styleFrom(
              foregroundColor: fg,
              minimumSize: const Size(36, 40),
              padding: const EdgeInsets.symmetric(horizontal: 6),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              textStyle: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
              ),
            );

            return Theme(
              data: readerTheme,
              child: Scaffold(
                backgroundColor: bg,
                appBar: AppBar(
                  titleSpacing: 0,
                  title: const Text(
                    'Đọc bài báo',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  actions: [
                    TextButton(
                      style: compactFontButtonStyle,
                      onPressed: fontSize <= 15
                          ? null
                          : () => auth.setReaderFontSize(fontSize - 1),
                      child: const Text('A−'),
                    ),
                    TextButton(
                      style: compactFontButtonStyle,
                      onPressed: fontSize >= 26
                          ? null
                          : () => auth.setReaderFontSize(fontSize + 1),
                      child: const Text('A+'),
                    ),
                    PopupMenuButton<String>(
                      tooltip: 'Màu nền đọc',
                      icon: const Icon(Icons.palette_outlined),
                      padding: const EdgeInsets.all(6),
                      onSelected: auth.setReaderThemeMode,
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'light', child: Text('Sáng')),
                        PopupMenuItem(value: 'sepia', child: Text('Sepia')),
                        PopupMenuItem(
                          value: 'dark',
                          child: Text('Tối dịu mắt'),
                        ),
                      ],
                    ),
                    if (article != null)
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: saved ? 'Bỏ lưu bài' : 'Lưu đọc Offline',
                        icon: Icon(
                          saved ? Icons.bookmark : Icons.bookmark_border,
                          color: saved
                              ? readerTheme.colorScheme.primary
                              : fg,
                        ),
                        onPressed: () => news.toggleBookmark(article),
                      ),
                    const SizedBox(width: 4),
                  ],
                ),
                body: ResponsiveContent(
                  child: detail.loadingArticle && article == null
                      ? const Padding(
                          padding: EdgeInsets.all(16),
                          child: ShimmerCardList(count: 3, height: 140),
                        )
                      : article == null
                          ? Padding(
                              padding: const EdgeInsets.all(16),
                              child: EmptyPanel(
                                detail.articleError ?? 'Không tìm thấy bài viết.',
                                retry: () => detail.load(widget.articleId),
                              ),
                            )
                          : ListView(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AspectRatio(
                                      aspectRatio: 16 / 9,
                                      child: ArenaImage(
                                        article.thumbnailUrl,
                                        esports: article.category == 'Esports',
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Wrap(
                                            spacing: 6,
                                            children: [
                                              CategoryLabel(
                                                article.category,
                                                game: article.game,
                                              ),
                                              RegionBadge(article.region),
                                            ],
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            article.title,
                                            style: GoogleFonts.lora(
                                              fontSize: 27,
                                              fontWeight: FontWeight.w700,
                                              height: 1.25,
                                              color: fg,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            '${article.sourceName} · ${arenaDateTime(article.publishedAt?.toIso8601String())} · ${article.readingTimeMinutes} phút đọc',
                                            style: TextStyle(
                                              color: fg.withValues(alpha: 0.78),
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 18),
                                          SelectableText(
                                            _extractBodyText(article),
                                            style: GoogleFonts.lora(
                                              fontSize: fontSize,
                                              height: 1.65,
                                              color: fg,
                                            ),
                                          ),
                                          if (article.sourceUrl != null) ...[
                                            const SizedBox(height: 20),
                                            OutlinedButton.icon(
                                              style: OutlinedButton.styleFrom(
                                                foregroundColor: fg,
                                                side: BorderSide(
                                                  color: fg.withValues(
                                                    alpha: 0.35,
                                                  ),
                                                ),
                                              ),
                                              onPressed: () async {
                                                final uri = Uri.tryParse(
                                                  article.sourceUrl!,
                                                );
                                                if (uri == null ||
                                                    !await launchUrl(
                                                      uri,
                                                      mode: LaunchMode
                                                          .externalApplication,
                                                    )) {
                                                  if (context.mounted) {
                                                    ScaffoldMessenger.of(context)
                                                        .showSnackBar(
                                                      const SnackBar(
                                                        content: Text(
                                                          'Không mở được liên kết nguồn.',
                                                        ),
                                                      ),
                                                    );
                                                  }
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.open_in_new_rounded,
                                                size: 18,
                                              ),
                                              label: const Text('Đọc tại nguồn'),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                Divider(
                                  height: 1,
                                  color: fg.withValues(alpha: 0.14),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Bình luận độc giả (${detail.commentCount})',
                                        style: readerTheme.textTheme.titleLarge
                                            ?.copyWith(color: fg),
                                      ),
                                      const SizedBox(height: 12),
                                      if (!auth.isLoggedIn)
                                        SizedBox(
                                          width: double.infinity,
                                          child: OutlinedButton.icon(
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor: fg,
                                              side: BorderSide(
                                                color:
                                                    fg.withValues(alpha: 0.35),
                                              ),
                                            ),
                                            onPressed: () =>
                                                showAuthBottomSheet(context),
                                            icon: const Icon(Icons.login),
                                            label: const Text(
                                              'Đăng nhập để tham gia bình luận',
                                            ),
                                          ),
                                        )
                                      else ...[
                                        TextField(
                                          controller: _commentController,
                                          maxLength: 300,
                                          maxLines: 2,
                                          style: TextStyle(color: fg),
                                          decoration: const InputDecoration(
                                            hintText: 'Viết bình luận của bạn…',
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: FilledButton.icon(
                                            onPressed: detail.sendingComment
                                                ? null
                                                : _sendComment,
                                            icon: const Icon(
                                              Icons.send_rounded,
                                              size: 18,
                                            ),
                                            label: Text(
                                              detail.sendingComment
                                                  ? 'Đang gửi…'
                                                  : 'Gửi bình luận',
                                            ),
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 14),
                                      if (detail.loadingComments &&
                                          detail.comments.isEmpty)
                                        const ShimmerCardList(
                                          count: 2,
                                          height: 72,
                                        ),
                                      if (detail.commentsError != null)
                                        OfflineBanner(
                                          message: detail.commentsError!,
                                          onRetry: () => detail.refreshComments(
                                            widget.articleId,
                                          ),
                                        ),
                                      if (!detail.loadingComments &&
                                          detail.commentsError == null &&
                                          detail.comments.isEmpty)
                                        Panel(
                                          background: surfaceCard,
                                          child: SizedBox(
                                            width: double.infinity,
                                            child: Column(
                                              children: [
                                                Icon(
                                                  Icons.chat_bubble_outline,
                                                  color: fg.withValues(
                                                    alpha: 0.65,
                                                  ),
                                                  size: 30,
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  'Chưa có bình luận nào. Hãy là người đầu tiên thảo luận!',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(color: fg),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      for (final c in detail.comments)
                                        Padding(
                                          padding:
                                              const EdgeInsets.only(bottom: 8),
                                          child: Panel(
                                            background: surfaceCard,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        c.displayName,
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.w700,
                                                          color: fg,
                                                        ),
                                                      ),
                                                    ),
                                                    Text(
                                                      arenaDateTime(
                                                        c.createdAt
                                                            ?.toIso8601String(),
                                                      ),
                                                      style: TextStyle(
                                                        color: fg.withValues(
                                                          alpha: 0.65,
                                                        ),
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  c.content,
                                                  style: TextStyle(color: fg),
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
          },
        ),
      );
}
