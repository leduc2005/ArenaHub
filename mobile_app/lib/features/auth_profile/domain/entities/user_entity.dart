class UserEntity {
  const UserEntity({
    required this.id,
    required this.email,
    required this.displayName,
    this.favoriteSports = const [],
    this.favoriteTeams = const [],
    this.createdAt,
  });

  final String id;
  final String email;
  final String displayName;
  final List<String> favoriteSports;
  final List<String> favoriteTeams;
  final DateTime? createdAt;
}

class TeamSuggestionEntity {
  const TeamSuggestionEntity({
    required this.name,
    this.sport = 'Football',
    this.game = 'Football',
    this.league = '',
  });

  final String name;
  final String sport;
  final String game;
  final String league;
}

class AuthSessionEntity {
  const AuthSessionEntity({required this.user, required this.token});
  final UserEntity user;
  final String token;
}

class AppSettingsEntity {
  const AppSettingsEntity({
    this.onboardingDone = false,
    this.favoriteSports = const [],
    this.favoriteTeams = const [],
    this.appThemeMode = 'light',
    this.readerThemeMode = 'light',
    this.readerFontSize = 18.0,
  });

  final bool onboardingDone;
  final List<String> favoriteSports;
  final List<String> favoriteTeams;
  final String appThemeMode; // 'dark' | 'light' | 'system'
  final String readerThemeMode; // 'light' | 'sepia' | 'dark'
  final double readerFontSize;

  AppSettingsEntity copyWith({
    bool? onboardingDone,
    List<String>? favoriteSports,
    List<String>? favoriteTeams,
    String? appThemeMode,
    String? readerThemeMode,
    double? readerFontSize,
  }) =>
      AppSettingsEntity(
        onboardingDone: onboardingDone ?? this.onboardingDone,
        favoriteSports: favoriteSports ?? this.favoriteSports,
        favoriteTeams: favoriteTeams ?? this.favoriteTeams,
        appThemeMode: appThemeMode ?? this.appThemeMode,
        readerThemeMode: readerThemeMode ?? this.readerThemeMode,
        readerFontSize: readerFontSize ?? this.readerFontSize,
      );
}
