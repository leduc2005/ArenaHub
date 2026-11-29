import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

typedef Json = Map<String, dynamic>;
Json object(Object? value) => Map<String, dynamic>.from(value as Map);
List<Json> objects(Object? value) =>
    (value as List? ?? []).map(object).toList();

String get serverUrl {
  const configured = String.fromEnvironment('API_BASE_URL');
  if (kIsWeb && configured == 'same-origin') return Uri.base.origin;
  if (configured.isNotEmpty) return configured.replaceAll(RegExp(r'/+$'), '');
  return !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? 'http://10.0.2.2:3000'
      : 'http://localhost:3000';
}

String arenaDay([int offset = 0]) {
  final date = DateTime.now().toUtc().add(Duration(hours: 7, days: offset));
  return date.toIso8601String().substring(0, 10);
}

String arenaTime(Object? raw) {
  final date = DateTime.tryParse('$raw')?.toUtc().add(const Duration(hours: 7));
  if (date == null) return '—';
  return date.toIso8601String().substring(11, 16);
}

class ArenaStore extends ChangeNotifier {
  ArenaStore(this.box);

  final Box<dynamic> box;
  final _secure = const FlutterSecureStorage();
  final _http = Dio(
    BaseOptions(
      baseUrl: '$serverUrl/api/v1',
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 7),
    ),
  );
  Json? user;
  String? _token;
  bool get onboarded => box.get('onboarded', defaultValue: false) == true;
  List<String> get teams => List<String>.from(box.get('teams') as List? ?? []);
  List<String> get sports =>
      List<String>.from(box.get('sports') as List? ?? []);
  String get theme => box.get('theme', defaultValue: 'light') as String;
  List<Json> get bookmarks => objects(box.get('bookmarks'));

  Json? cached(String path, [Map<String, String> query = const {}]) {
    final value = box.get(_cacheKey(path, query));
    return value is Map ? object(value) : null;
  }

  String _cacheKey(String path, Map<String, String> query) =>
      Uri(path: path, queryParameters: query.isEmpty ? null : query).toString();

  Future<Json> request(
    String path, {
    String method = 'GET',
    Map<String, String> query = const {},
    Json? data,
    bool cache = false,
  }) async {
    final response = await _http.request<dynamic>(
      path,
      queryParameters: query,
      data: data,
      options: Options(
        method: method,
        headers: {if (_token != null) 'Authorization': 'Bearer $_token'},
      ),
    );
    final result = object(response.data);
    if (cache) {
      final key = _cacheKey(path, query);
      final keys = List<String>.from(box.get('cache_keys') as List? ?? []);
      keys.remove(key);
      keys.add(key);
      if (keys.length > 100) await box.delete(keys.removeAt(0));
      await box.put(key, result);
      await box.put('cache_keys', keys);
    }
    return result;
  }

  Future<void> restore() async {
    try {
      _token = await _secure.read(key: 'token');
      if (_token == null) return;
      user = await request('/users/me');
      notifyListeners();
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) await logout();
    } catch (_) {
      // Guests can read cached content if secure storage is unavailable.
    }
  }

  Future<void> authenticate(bool register, Json fields) async {
    final result = await request(
      register ? '/auth/register' : '/auth/login',
      method: 'POST',
      data: fields,
    );
    _token = result['token'] as String;
    user = object(result['user']);
    try {
      await _secure.write(key: 'token', value: _token);
    } catch (_) {
      // A session can still be used until the app is closed.
    }
    notifyListeners();
  }

  Future<void> logout() async {
    _token = null;
    user = null;
    notifyListeners();
    await _secure.delete(key: 'token');
  }

  Future<void> preferences(List<String> sports, List<String> teams) async {
    await box.putAll({'onboarded': true, 'sports': sports, 'teams': teams});
    notifyListeners();
    if (user == null) return;
    user = await request(
      '/users/me/preferences',
      method: 'PUT',
      data: {'favoriteSports': sports, 'favoriteTeams': teams},
    );
    notifyListeners();
  }

  Future<void> changeTheme(String value) async {
    await box.put('theme', value);
    notifyListeners();
  }

  bool saved(Object? id) => bookmarks.any((item) => item['id'] == id);

  Future<void> toggleBookmark(Json article) async {
    final items = bookmarks;
    final id = article['id'];
    if (items.any((item) => item['id'] == id)) {
      items.removeWhere((item) => item['id'] == id);
    } else {
      items.insert(0, article);
    }
    await box.put('bookmarks', items);
    notifyListeners();
  }
}

String errorMessage(Object error) {
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
  }
  return 'Không thể kết nối với ArenaHub. Hãy thử lại.';
}
