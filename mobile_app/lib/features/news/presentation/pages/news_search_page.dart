import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/widgets/shared_widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/usecases/news_usecases.dart';
import '../widgets/article_tile.dart';

class NewsSearchPage extends StatefulWidget {
  const NewsSearchPage({super.key});

  @override
  State<NewsSearchPage> createState() => _NewsSearchPageState();
}

class _NewsSearchPageState extends State<NewsSearchPage> {
  final _controller = TextEditingController();
  final _getNews = sl<GetNewsUseCase>();
  Timer? _debounce;
  List<ArticleEntity> _results = const [];
  bool _loading = false;
  String? _error;
  int _sequence = 0;

  Future<void> _search(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _results = const [];
        _loading = false;
        _error = null;
      });
      return;
    }
    final run = ++_sequence;
    setState(() {
      _loading = true;
      _error = null;
    });
    final res = await _getNews(GetNewsParams(search: trimmed));
    if (!mounted || run != _sequence) return;
    res.fold(
      (failure) => setState(() {
        _error = failure.message;
        _loading = false;
      }),
      (page) => setState(() {
        _results = page.items;
        _loading = false;
      }),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tìm kiếm tin tức')),
        body: ResponsiveContent(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
                child: TextField(
                  autofocus: true,
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Tìm theo tiêu đề, đội bóng, tuyển thủ…',
                    suffixIcon: _controller.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _controller.clear();
                              _search('');
                            },
                            icon: const Icon(Icons.close),
                          ),
                  ),
                  onChanged: (value) {
                    setState(() {});
                    _debounce?.cancel();
                    _debounce = Timer(
                      const Duration(milliseconds: 300),
                      () => _search(value),
                    );
                  },
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    if (_loading) const ShimmerCardList(count: 3, height: 96),
                    if (_error != null)
                      EmptyPanel(
                        _error!,
                        retry: () => _search(_controller.text),
                        icon: Icons.cloud_off_outlined,
                      ),
                    if (!_loading && _error == null && _results.isEmpty)
                      EmptyPanel(
                        _controller.text.trim().isEmpty
                            ? 'Nhập từ khóa để tìm bài viết Bóng đá & Esports.'
                            : 'Không tìm thấy bài viết nào cho "${_controller.text.trim()}".',
                        icon: Icons.search_off_rounded,
                      ),
                    for (final article in _results)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: ArticleTile(article: article),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
