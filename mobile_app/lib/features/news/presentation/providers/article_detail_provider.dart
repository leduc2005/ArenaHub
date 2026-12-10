import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/article_entity.dart';
import '../../domain/repositories/news_repository.dart';
import '../../domain/usecases/news_usecases.dart';

class ArticleDetailProvider extends ChangeNotifier {
  ArticleDetailProvider({
    required this.repository,
    required this.getArticleDetailUseCase,
    required this.getArticleCommentsUseCase,
    required this.postArticleCommentUseCase,
  });

  final NewsRepository repository;
  final GetArticleDetailUseCase getArticleDetailUseCase;
  final GetArticleCommentsUseCase getArticleCommentsUseCase;
  final PostArticleCommentUseCase postArticleCommentUseCase;

  ArticleEntity? _article;
  List<ArticleCommentEntity> _comments = const [];
  int _commentCount = 0;
  bool _loadingArticle = false;
  bool _loadingComments = false;
  bool _sendingComment = false;
  String? _commentsError;
  String? _articleError;

  ArticleEntity? get article => _article;
  List<ArticleCommentEntity> get comments => _comments;
  int get commentCount => _commentCount;
  bool get loadingArticle => _loadingArticle;
  bool get loadingComments => _loadingComments;
  bool get sendingComment => _sendingComment;
  String? get commentsError => _commentsError;
  String? get articleError => _articleError;

  Future<void> load(String articleId, {ArticleEntity? initial}) async {
    _article = repository.getCachedArticle(articleId) ?? initial;
    final cachedComments = repository.getCachedComments(articleId);
    if (cachedComments != null) {
      _comments = cachedComments.items;
      _commentCount = cachedComments.count;
    }
    _loadingArticle = _article == null;
    _articleError = null;
    notifyListeners();

    await Future.wait([
      _fetchArticle(articleId),
      refreshComments(articleId),
    ]);
  }

  Future<void> _fetchArticle(String articleId) async {
    final result = await getArticleDetailUseCase(articleId);
    result.fold(
      (failure) {
        if (_article == null) _articleError = failure.message;
      },
      (data) {
        _article = data;
        _articleError = null;
      },
    );
    _loadingArticle = false;
    notifyListeners();
  }

  Future<void> refreshComments(String articleId) async {
    _loadingComments = true;
    _commentsError = null;
    notifyListeners();

    final result = await getArticleCommentsUseCase(articleId);
    result.fold(
      (failure) => _commentsError = failure.message,
      (data) {
        _comments = data.items;
        _commentCount = data.count;
        _commentsError = null;
      },
    );
    _loadingComments = false;
    notifyListeners();
  }

  Future<Failure?> postComment(String articleId, String content) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return null;
    _sendingComment = true;
    notifyListeners();

    final result = await postArticleCommentUseCase(
      PostArticleCommentParams(articleId: articleId, content: trimmed),
    );
    Failure? failure;
    result.fold(
      (f) => failure = f,
      (created) {
        _comments = [created, ..._comments];
        _commentCount += 1;
      },
    );
    _sendingComment = false;
    notifyListeners();
    return failure;
  }
}
