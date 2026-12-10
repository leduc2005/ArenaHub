import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final AuthRemoteDataSource remote;
  final AuthLocalDataSource local;

  @override
  Future<Either<Failure, AuthSessionEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final session = await remote.login(email: email, password: password);
      await local.saveToken(session.token);
      return Right(session);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể đăng nhập. Hãy thử lại.'));
    }
  }

  @override
  Future<Either<Failure, AuthSessionEntity>> register({
    required String email,
    required String displayName,
    required String password,
  }) async {
    try {
      final session = await remote.register(
        email: email,
        displayName: displayName,
        password: password,
      );
      await local.saveToken(session.token);
      return Right(session);
    } on ValidationException catch (e) {
      return Left(ValidationFailure(e.message));
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể tạo tài khoản. Hãy thử lại.'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> restoreSession() async {
    final token = await local.loadToken();
    if (token == null || token.isEmpty) return const Right(null);
    try {
      final user = await remote.getCurrentUser();
      return Right(user);
    } on AuthException {
      await local.saveToken(null);
      return const Right(null);
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Right(null);
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> updatePreferences({
    required List<String> favoriteSports,
    required List<String> favoriteTeams,
    required bool isLoggedIn,
  }) async {
    final next = local.loadSettings().copyWith(
          onboardingDone: true,
          favoriteSports: favoriteSports,
          favoriteTeams: favoriteTeams,
        );
    await local.saveSettings(next);
    if (!isLoggedIn) return const Right(null);
    try {
      final user = await remote.updatePreferences(
        favoriteSports: favoriteSports,
        favoriteTeams: favoriteTeams,
      );
      return Right(user);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on OfflineException catch (e) {
      return Left(OfflineFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(ServerFailure('Không thể đồng bộ sở thích lên máy chủ.'));
    }
  }

  @override
  Future<List<TeamSuggestionEntity>> searchTeams({String query = ''}) async {
    try {
      final remoteList = await remote.getTeamSuggestions(query: query);
      if (remoteList.isNotEmpty) return remoteList;
    } catch (_) {
      // Fall back to built-in catalog when offline or unreachable.
    }
    return _filterLocalCatalog(query);
  }

  @override
  Future<void> logout() => local.saveToken(null);

  @override
  AppSettingsEntity loadSettings() => local.loadSettings();

  @override
  Future<void> saveSettings(AppSettingsEntity settings) =>
      local.saveSettings(settings);
}

const List<TeamSuggestionEntity> _fallbackTeams = [
  TeamSuggestionEntity(name: 'Real Madrid', league: 'LaLiga'),
  TeamSuggestionEntity(name: 'Barcelona', league: 'LaLiga'),
  TeamSuggestionEntity(name: 'Arsenal', league: 'Premier League'),
  TeamSuggestionEntity(name: 'Man City', league: 'Premier League'),
  TeamSuggestionEntity(name: 'Liverpool', league: 'Premier League'),
  TeamSuggestionEntity(name: 'Man United', league: 'Premier League'),
  TeamSuggestionEntity(name: 'Chelsea', league: 'Premier League'),
  TeamSuggestionEntity(name: 'Bayern Munich', league: 'Bundesliga'),
  TeamSuggestionEntity(name: 'Borussia Dortmund', league: 'Bundesliga'),
  TeamSuggestionEntity(name: 'Inter Milan', league: 'Serie A'),
  TeamSuggestionEntity(name: 'AC Milan', league: 'Serie A'),
  TeamSuggestionEntity(name: 'PSG', league: 'Ligue 1'),
  TeamSuggestionEntity(name: 'Đội tuyển Việt Nam', league: 'Bóng đá Việt Nam'),
  TeamSuggestionEntity(name: 'CAHN', league: 'V-League'),
  TeamSuggestionEntity(name: 'Hà Nội FC', league: 'V-League'),
  TeamSuggestionEntity(name: 'Thể Công Viettel', league: 'V-League'),
  TeamSuggestionEntity(name: 'T1', sport: 'Esports', game: 'LoL', league: 'LCK'),
  TeamSuggestionEntity(name: 'Gen.G', sport: 'Esports', game: 'LoL', league: 'LCK'),
  TeamSuggestionEntity(name: 'GAM Esports', sport: 'Esports', game: 'LoL', league: 'VCS / LCP'),
  TeamSuggestionEntity(name: 'G2 Esports', sport: 'Esports', game: 'LoL', league: 'LEC'),
  TeamSuggestionEntity(name: 'Paper Rex', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific'),
  TeamSuggestionEntity(name: 'Sentinels', sport: 'Esports', game: 'Valorant', league: 'VCT Americas'),
  TeamSuggestionEntity(name: 'DRX', sport: 'Esports', game: 'Valorant', league: 'VCT Pacific'),
  TeamSuggestionEntity(name: 'Fnatic', sport: 'Esports', game: 'Valorant', league: 'VCT EMEA'),
  TeamSuggestionEntity(name: 'Saigon Phantom', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC'),
  TeamSuggestionEntity(name: 'FPT x Flash', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC'),
  TeamSuggestionEntity(name: 'One Star Esports', sport: 'Esports', game: 'AoV', league: 'ĐTDV / AIC'),
  TeamSuggestionEntity(name: 'Buriram United', sport: 'Esports', game: 'AoV', league: 'RPL / AIC'),
];

String _foldVietnamese(String input) {
  const from = 'àáạảãâầấậẩẫăằắặẳẵèéẹẻẽêềếệểễìíịỉĩòóọỏõôồốộổỗơờớợởỡùúụủũưừứựửữỳýỵỷỹđ';
  const to = 'aaaaaaaaaaaaaaaaaeeeeeeeeeeeiiiiiooooooooooooooooouuuuuuuuuuuyyyyyd';
  final lower = input.toLowerCase().trim();
  final buf = StringBuffer();
  for (final rune in lower.runes) {
    final ch = String.fromCharCode(rune);
    final idx = from.indexOf(ch);
    buf.write(idx >= 0 ? to[idx] : ch);
  }
  return buf.toString();
}

List<TeamSuggestionEntity> _filterLocalCatalog(String query) {
  final q = _foldVietnamese(query);
  if (q.isEmpty) return _fallbackTeams;
  return _fallbackTeams
      .where((item) =>
          _foldVietnamese(item.name).contains(q) ||
          _foldVietnamese(item.league).contains(q) ||
          _foldVietnamese(item.game).contains(q))
      .toList();
}
