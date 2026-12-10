import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_service.dart';
import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  });

  Future<AuthSessionEntity> register({
    required String email,
    required String displayName,
    required String password,
  });

  Future<UserModel> getCurrentUser();

  Future<UserModel> updatePreferences({
    required List<String> favoriteSports,
    required List<String> favoriteTeams,
  });

  Future<List<TeamSuggestionEntity>> getTeamSuggestions({String query = ''});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._client);
  final DioClient _client;

  @override
  Future<AuthSessionEntity> login({
    required String email,
    required String password,
  }) async {
    final json = await _client.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    return AuthSessionEntity(
      user: UserModel.fromJson(asJsonMap(json['user'])),
      token: json['token'] as String,
    );
  }

  @override
  Future<AuthSessionEntity> register({
    required String email,
    required String displayName,
    required String password,
  }) async {
    final json = await _client.post('/auth/register', data: {
      'email': email,
      'displayName': displayName,
      'password': password,
    });
    return AuthSessionEntity(
      user: UserModel.fromJson(asJsonMap(json['user'])),
      token: json['token'] as String,
    );
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final json = await _client.get('/users/me');
    return UserModel.fromJson(json);
  }

  @override
  Future<UserModel> updatePreferences({
    required List<String> favoriteSports,
    required List<String> favoriteTeams,
  }) async {
    final json = await _client.put('/users/me/preferences', data: {
      'favoriteSports': favoriteSports,
      'favoriteTeams': favoriteTeams,
    });
    return UserModel.fromJson(json);
  }

  @override
  Future<List<TeamSuggestionEntity>> getTeamSuggestions({
    String query = '',
  }) async {
    final json = await _client.get(
      '/teams',
      queryParameters: query.trim().isEmpty ? null : {'q': query.trim()},
    );
    final items = json['items'] as List? ?? const [];
    return items.map((raw) {
      final map = asJsonMap(raw);
      return TeamSuggestionEntity(
        name: map['name'] as String? ?? '',
        sport: map['sport'] as String? ?? 'Football',
        game: map['game'] as String? ?? 'Football',
        league: map['league'] as String? ?? '',
      );
    }).where((item) => item.name.isNotEmpty).toList();
  }
}
