import '../../../../core/network/dio_client.dart';
import '../../../../core/storage/hive_service.dart';
import '../models/match_model.dart';

abstract class MatchRemoteDataSource {
  Future<List<MatchModel>> getMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  });

  Future<MatchModel> getMatchDetail(String id);

  Future<MatchModel> simulateMatchEvent(String id, {bool forceGoal = false});

  Future<List<MatchCommentModel>> getMatchComments(String matchId);

  Future<MatchCommentModel> postMatchComment({
    required String matchId,
    required String content,
  });
}

class MatchRemoteDataSourceImpl implements MatchRemoteDataSource {
  MatchRemoteDataSourceImpl(this._client);
  final DioClient _client;

  @override
  Future<List<MatchModel>> getMatches({
    required String dateFrom,
    required String dateTo,
    String sportType = '',
    String game = '',
    String status = '',
    String league = '',
  }) async {
    final query = <String, dynamic>{
      'dateFrom': dateFrom,
      'dateTo': dateTo,
      'source': 'internet',
      if (sportType.isNotEmpty) 'sportType': sportType,
      if (game.isNotEmpty) 'game': game,
      if (status.isNotEmpty) 'status': status,
      if (league.isNotEmpty) 'league': league,
    };
    final json = await _client.get('/matches', queryParameters: query);
    return asJsonList(json['items']).map(MatchModel.fromJson).toList();
  }

  @override
  Future<MatchModel> getMatchDetail(String id) async {
    final json = await _client.get('/matches/${Uri.encodeComponent(id)}');
    return MatchModel.fromJson(json);
  }

  @override
  Future<MatchModel> simulateMatchEvent(
    String id, {
    bool forceGoal = false,
  }) async {
    final json = await _client.post(
      '/matches/${Uri.encodeComponent(id)}/simulate-event',
      data: {'forceGoal': forceGoal},
    );
    return MatchModel.fromJson(json);
  }

  @override
  Future<List<MatchCommentModel>> getMatchComments(String matchId) async {
    final json =
        await _client.get('/matches/${Uri.encodeComponent(matchId)}/comments');
    return asJsonList(json['items']).map(MatchCommentModel.fromJson).toList();
  }

  @override
  Future<MatchCommentModel> postMatchComment({
    required String matchId,
    required String content,
  }) async {
    final json = await _client.post(
      '/matches/${Uri.encodeComponent(matchId)}/comments',
      data: {'content': content},
    );
    return MatchCommentModel.fromJson(json);
  }
}
