import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({required this.email, required this.password});
  final String email;
  final String password;
}

class LoginUseCase extends UseCase<AuthSessionEntity, LoginParams> {
  LoginUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSessionEntity>> call(LoginParams params) =>
      _repository.login(email: params.email, password: params.password);
}

class RegisterParams {
  const RegisterParams({
    required this.email,
    required this.displayName,
    required this.password,
  });
  final String email;
  final String displayName;
  final String password;
}

class RegisterUseCase extends UseCase<AuthSessionEntity, RegisterParams> {
  RegisterUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, AuthSessionEntity>> call(RegisterParams params) =>
      _repository.register(
        email: params.email,
        displayName: params.displayName,
        password: params.password,
      );
}

class RestoreSessionUseCase extends UseCase<UserEntity?, NoParams> {
  RestoreSessionUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity?>> call(NoParams params) =>
      _repository.restoreSession();
}

class UpdatePreferencesParams {
  const UpdatePreferencesParams({
    required this.favoriteSports,
    required this.favoriteTeams,
    required this.isLoggedIn,
  });
  final List<String> favoriteSports;
  final List<String> favoriteTeams;
  final bool isLoggedIn;
}

class UpdatePreferencesUseCase
    extends UseCase<UserEntity?, UpdatePreferencesParams> {
  UpdatePreferencesUseCase(this._repository);
  final AuthRepository _repository;

  @override
  Future<Either<Failure, UserEntity?>> call(UpdatePreferencesParams params) =>
      _repository.updatePreferences(
        favoriteSports: params.favoriteSports,
        favoriteTeams: params.favoriteTeams,
        isLoggedIn: params.isLoggedIn,
      );
}
