import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthLocalDataSource {
  String? get token;
  Future<String?> loadToken();
  Future<void> saveToken(String? token);
  AppSettingsEntity loadSettings();
  Future<void> saveSettings(AppSettingsEntity settings);
}

class AuthLocalDataSourceImpl implements AuthLocalDataSource {
  AuthLocalDataSourceImpl(this._hive);
  final HiveService _hive;

  @override
  String? get token => _hive.token;

  @override
  Future<String?> loadToken() => _hive.loadToken();

  @override
  Future<void> saveToken(String? token) => _hive.saveToken(token);

  @override
  AppSettingsEntity loadSettings() {
    final box = _hive.appStateBox;
    final storedTheme = box.get('appThemeMode', defaultValue: 'light');
    return AppSettingsEntity(
      onboardingDone: box.get('onboardingDone', defaultValue: false) == true,
      favoriteSports: List<String>.from(
        box.get('favoriteSports') as List? ?? const [],
      ),
      favoriteTeams: List<String>.from(
        box.get('favoriteTeams') as List? ?? const [],
      ),
      // Migrate the removed "system" option (and unknown legacy values) to light.
      appThemeMode: storedTheme == 'dark' ? 'dark' : 'light',
      readerThemeMode:
          box.get('readerThemeMode', defaultValue: 'light') as String,
      readerFontSize: (box.get('readerFontSize', defaultValue: 18.0) as num)
          .toDouble(),
    );
  }

  @override
  Future<void> saveSettings(AppSettingsEntity settings) async {
    await _hive.appStateBox.putAll({
      'onboardingDone': settings.onboardingDone,
      'favoriteSports': settings.favoriteSports,
      'favoriteTeams': settings.favoriteTeams,
      'appThemeMode': settings.appThemeMode,
      'readerThemeMode': settings.readerThemeMode,
      'readerFontSize': settings.readerFontSize,
    });
  }
}
