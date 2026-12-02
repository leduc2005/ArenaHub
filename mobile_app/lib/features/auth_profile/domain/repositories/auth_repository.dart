import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, AuthSessionEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, AuthSessionEntity>> register({
    required String email,
    required String displayName,
    required String password,
  });

  Future<Either<Failure, UserEntity?>> restoreSession();

  Future<Either<Failure, UserEntity?>> updatePreferences({
    required List<String> favoriteSports,
    required List<String> favoriteTeams,
    required bool isLoggedIn,
  });

  Future<List<TeamSuggestionEntity>> searchTeams({String query = ''});

  Future<void> logout();

  AppSettingsEntity loadSettings();
  Future<void> saveSettings(AppSettingsEntity settings);
}
