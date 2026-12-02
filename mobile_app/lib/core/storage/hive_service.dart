import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

typedef JsonMap = Map<String, dynamic>;

JsonMap asJsonMap(Object? value) =>
    Map<String, dynamic>.from(value as Map);

List<JsonMap> asJsonList(Object? value) =>
    (value as List? ?? const []).map(asJsonMap).toList();

class HiveService {
  HiveService({
    required this.newsCacheBox,
    required this.bookmarksBox,
    required this.videosCacheBox,
    required this.matchesCacheBox,
    required this.appStateBox,
    FlutterSecureStorage? secureStorage,
  }) : _secure = secureStorage ?? const FlutterSecureStorage();

  static const newsCacheName = 'news_cache_box';
  static const bookmarksName = 'bookmarks_box';
  static const videosCacheName = 'videos_cache_box';
  static const matchesCacheName = 'matches_cache_box';
  static const appStateName = 'app_state_box';
  static const _tokenKey = 'jwt_token';

  final Box<dynamic> newsCacheBox;
  final Box<dynamic> bookmarksBox;
  final Box<dynamic> videosCacheBox;
  final Box<dynamic> matchesCacheBox;
  final Box<dynamic> appStateBox;
  final FlutterSecureStorage _secure;

  String? _cachedToken;
  String? get token => _cachedToken;

  static Future<HiveService> init() async {
    await Hive.initFlutter();
    final results = await Future.wait([
      Hive.openBox<dynamic>(newsCacheName),
      Hive.openBox<dynamic>(bookmarksName),
      Hive.openBox<dynamic>(videosCacheName),
      Hive.openBox<dynamic>(matchesCacheName),
      Hive.openBox<dynamic>(appStateName),
    ]);
    final service = HiveService(
      newsCacheBox: results[0],
      bookmarksBox: results[1],
      videosCacheBox: results[2],
      matchesCacheBox: results[3],
      appStateBox: results[4],
    );
    await service.loadToken();
    return service;
  }

  Future<String?> loadToken() async {
    try {
      _cachedToken = await _secure.read(key: _tokenKey);
    } catch (_) {
      _cachedToken = appStateBox.get(_tokenKey) as String?;
    }
    return _cachedToken;
  }

  Future<void> saveToken(String? token) async {
    _cachedToken = token;
    try {
      if (token == null) {
        await _secure.delete(key: _tokenKey);
      } else {
        await _secure.write(key: _tokenKey, value: token);
      }
    } catch (_) {
      // Fallback to Hive app_state_box if secure storage is unavailable on a device.
      if (token == null) {
        await appStateBox.delete(_tokenKey);
      } else {
        await appStateBox.put(_tokenKey, token);
      }
    }
  }

  Future<void> putWithLimit(Box<dynamic> box, String key, Object value,
      {int maxEntries = 60}) async {
    const indexKey = '__keys__';
    final keys = List<String>.from(box.get(indexKey) as List? ?? const []);
    keys.remove(key);
    keys.add(key);
    while (keys.length > maxEntries) {
      await box.delete(keys.removeAt(0));
    }
    await box.put(key, value);
    await box.put(indexKey, keys);
  }
}
