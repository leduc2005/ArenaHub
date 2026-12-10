import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/news_repository.dart';
import '../../domain/usecases/news_usecases.dart';

class NewsProvider extends ChangeNotifier {
  NewsProvider({
    required this.repository,
    required this.getNewsUseCase,
  }) {
    _bookmarks = repository.getBookmarks();
  }

  final NewsRepository repository;
  final GetNewsUseCase getNewsUseCase;

  static const regionLabels = ['Tất cả khu vực', 'Việt Nam', 'Quốc tế'];
  static const esportsGameLabels = ['Tất cả game', 'LMHT', 'Valorant', 'Liên Quân'];

  String _selectedCategory = 'Tất cả';
  String _selectedRegion = regionLabels.first;
  String _selectedGame = esportsGameLabels.first;
  List<ArticleEntity> _items = const [];
  List<ArticleEntity> _bookmarks = const [];
  int _page = 1;
  bool _hasMore = false;
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _sequence = 0;

  String get selectedCategory => _selectedCategory;
  String get selectedRegion => _selectedRegion;
  String get selectedGame => _selectedGame;
  List<ArticleEntity> get items => _items;
  List<ArticleEntity> get bookmarks => _bookmarks;
  bool get hasMore => _hasMore;
  bool get loading => _loading;
  bool get offline => _offline;
  String? get error => _error;

  List<ArticleEntity> get heroArticles {
    if (_selectedCategory != 'Tất cả' ||
        _selectedRegion != regionLabels.first) {
      return const [];
    }
    final featured = _items.where((item) => item.featured).take(3).toList();
    if (featured.isNotEmpty) return featured;
    final withThumb = _items
        .where((item) => (item.thumbnailUrl ?? '').trim().isNotEmpty)
        .take(3)
        .toList();
    return withThumb.isNotEmpty ? withThumb : _items.take(3).toList();
  }

  bool isBookmarked(String articleId) => repository.isBookmarked(articleId);

  Future<void> toggleBookmark(ArticleEntity article) async {
    _bookmarks = await repository.toggleBookmark(article);
    notifyListeners();
  }

  String _apiCategory(String label) => switch (label) {
        'Bóng đá' => 'Football',
        'Esports' => 'Esports',
        _ => '',
      };

  String _apiRegion(String label) => switch (label) {
        'Việt Nam' => 'VN',
        'Quốc tế' => 'INTL',
        _ => '',
      };

  String _apiGame(String label) => switch (label) {
        'LMHT' => 'LoL',
        'Valorant' => 'Valorant',
        'Liên Quân' => 'AoV',
        _ => '',
      };

  Future<void> selectCategory(String label, {List<String> favoriteTeams = const []}) {
    _selectedCategory = label;
    if (label != 'Esports') _selectedGame = esportsGameLabels.first;
    return loadNews(favoriteTeams: favoriteTeams);
  }

  Future<void> selectRegion(String label, {List<String> favoriteTeams = const []}) {
    _selectedRegion = label;
    return loadNews(favoriteTeams: favoriteTeams);
  }

  Future<void> selectGame(String label, {List<String> favoriteTeams = const []}) {
    _selectedGame = label;
    return loadNews(favoriteTeams: favoriteTeams);
  }

  Future<void> loadNews({
    bool append = false,
    List<String> favoriteTeams = const [],
  }) async {
    final run = ++_sequence;
    final targetPage = append ? _page + 1 : 1;
    final category = _apiCategory(_selectedCategory);
    final region = _selectedCategory == 'Đội yêu thích'
        ? ''
        : _apiRegion(_selectedRegion);
    final game = _selectedCategory == 'Esports' ? _apiGame(_selectedGame) : '';
    final teams = _selectedCategory == 'Đội yêu thích'
        ? favoriteTeams
        : const <String>[];

    if (_selectedCategory == 'Đội yêu thích' && teams.isEmpty) {
      _items = const [];
      _hasMore = false;
      _loading = false;
      _offline = false;
      _error = null;
      notifyListeners();
      return;
    }

    if (!append) {
      final cached = repository.getCachedNews(
        category: category,
        region: region,
        game: game,
        teams: teams,
        page: 1,
      );
      _items = cached?.items ?? const [];
      _hasMore = cached?.hasMore ?? false;
    }
    _loading = true;
    _error = null;
    _offline = false;
    notifyListeners();

    final result = await getNewsUseCase(
      GetNewsParams(
        category: category,
        region: region,
        game: game,
        teams: teams,
        page: targetPage,
      ),
    );
    if (run != _sequence) return;

    result.fold(
      (failure) {
        _offline = failure is OfflineFailure;
        _error = failure.message;
      },
      (data) {
        if (append) {
          final existingIds = _items.map((e) => e.id).toSet();
          _items = [
            ..._items,
            ...data.items.where((item) => !existingIds.contains(item.id)),
          ];
        } else {
          _items = data.items;
        }
        _page = targetPage;
        _hasMore = data.hasMore;
        _offline = false;
        _error = null;
      },
    );
    _loading = false;
    notifyListeners();
  }
}
