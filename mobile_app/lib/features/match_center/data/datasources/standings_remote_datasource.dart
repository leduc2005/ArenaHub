import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/standings_model.dart';

class StandingsRemoteDataSource {
  StandingsRemoteDataSource(this._client);

  final DioClient _client;

  Future<List<CompetitionModel>> getCompetitions() async {
    final json = await _client.get('/competitions');
    return asJsonList(json['items']).map(CompetitionModel.fromJson).toList();
  }

  Future<StandingsModel> getStandings(String league) async {
    final json = await _client.get(
      '/standings',
      queryParameters: {'league': league},
    );
    return StandingsModel.fromJson(json);
  }

  Future<TeamProfileModel> getTeamProfile({
    required String league,
    required String teamId,
  }) async {
    final json = await _client.get(
      '/teams/${Uri.encodeComponent(teamId)}/profile',
      queryParameters: {'league': league},
    );
    return TeamProfileModel.fromJson(json);
  }
}
