import 'package:flutter/material.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this.repository,
    required this.loginUseCase,
    required this.registerUseCase,
    required this.restoreSessionUseCase,
    required this.updatePreferencesUseCase,
  }) : _settings = repository.loadSettings();

  final AuthRepository repository;
  final LoginUseCase loginUseCase;
  final RegisterUseCase registerUseCase;
  final RestoreSessionUseCase restoreSessionUseCase;
  final UpdatePreferencesUseCase updatePreferencesUseCase;

  UserEntity? _user;
  AppSettingsEntity _settings;
  bool _initialized = false;
  bool _submitting = false;
  String? _error;

  UserEntity? get user => _user;
  bool get isLoggedIn => _user != null;
  bool get initialized => _initialized;
  bool get submitting => _submitting;
  String? get error => _error;
  AppSettingsEntity get settings => _settings;

  bool get onboardingDone => _settings.onboardingDone;
  List<String> get favoriteSports => _settings.favoriteSports;
  List<String> get favoriteTeams => _settings.favoriteTeams;
  String get appThemeMode => _settings.appThemeMode;
  String get readerThemeMode => _settings.readerThemeMode;
  double get readerFontSize => _settings.readerFontSize;

  ThemeMode get themeMode => switch (_settings.appThemeMode) {
        'dark' => ThemeMode.dark,
        'system' => ThemeMode.system,
        _ => ThemeMode.light,
      };

  Future<void> initialize() async {
    _settings = repository.loadSettings();
    final result = await restoreSessionUseCase(const NoParams());
    result.fold(
      (_) {},
      (restoredUser) => _user = restoredUser,
    );
    _initialized = true;
    notifyListeners();
  }

  Future<String?> authenticate({
    required bool register,
    required String email,
    required String password,
    String displayName = '',
  }) async {
    _submitting = true;
    _error = null;
    notifyListeners();

    final result = register
        ? await registerUseCase(
            RegisterParams(
              email: email,
              displayName: displayName,
              password: password,
            ),
          )
        : await loginUseCase(LoginParams(email: email, password: password));

    String? errorMsg;
    result.fold(
      (failure) {
        _error = failure.message;
        errorMsg = failure.message;
      },
      (session) {
        _user = session.user;
        _error = null;
      },
    );
    _submitting = false;
    notifyListeners();
    return errorMsg;
  }

  Future<String?> savePreferences({
    required List<String> sports,
    required List<String> teams,
  }) async {
    _settings = _settings.copyWith(
      onboardingDone: true,
      favoriteSports: sports,
      favoriteTeams: teams,
    );
    notifyListeners();

    final result = await updatePreferencesUseCase(
      UpdatePreferencesParams(
        favoriteSports: sports,
        favoriteTeams: teams,
        isLoggedIn: isLoggedIn,
      ),
    );
    String? errorMsg;
    result.fold(
      (failure) => errorMsg = failure.message,
      (updatedUser) {
        if (updatedUser != null) _user = updatedUser;
      },
    );
    notifyListeners();
    return errorMsg;
  }

  Future<void> setAppThemeMode(String mode) async {
    _settings = _settings.copyWith(appThemeMode: mode);
    await repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setReaderFontSize(double size) async {
    final clamped = size.clamp(15.0, 26.0);
    _settings = _settings.copyWith(readerFontSize: clamped);
    await repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<void> setReaderThemeMode(String mode) async {
    _settings = _settings.copyWith(readerThemeMode: mode);
    await repository.saveSettings(_settings);
    notifyListeners();
  }

  Future<List<TeamSuggestionEntity>> searchTeams({String query = ''}) =>
      repository.searchTeams(query: query);

  Future<void> logout() async {
    _user = null;
    notifyListeners();
    await repository.logout();
  }
}
