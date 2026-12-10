import 'package:flutter/foundation.dart';

import '../../data/datasources/standings_remote_datasource.dart';
import '../../domain/entities/standings_entity.dart';

class StandingsProvider extends ChangeNotifier {
  StandingsProvider(this._remote);

  final StandingsRemoteDataSource _remote;

  List<CompetitionEntity> _competitions = const [];
  StandingsEntity? _standings;
  TeamProfileEntity? _team;
  bool _loading = false;
  String? _error;

  List<CompetitionEntity> get competitions => _competitions;
  StandingsEntity? get standings => _standings;
  TeamProfileEntity? get team => _team;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> initialize({String initialLeague = 'eng.1'}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _competitions = await _remote.getCompetitions();
      await _loadStandings(initialLeague, notify: false);
    } catch (_) {
      _error = 'Không thể tải bảng xếp hạng. Hãy thử lại.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> selectCompetition(String league) async {
    if (_standings?.competition.slug == league && _error == null) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      await _loadStandings(league, notify: false);
    } catch (_) {
      _error = 'Không thể tải bảng xếp hạng của giải này.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> loadTeam({
    required String league,
    required String teamId,
  }) async {
    _loading = true;
    _error = null;
    _team = null;
    notifyListeners();
    try {
      _team = await _remote.getTeamProfile(league: league, teamId: teamId);
    } catch (_) {
      _error = 'Không thể tải thông tin đội bóng. Hãy thử lại.';
    }
    _loading = false;
    notifyListeners();
  }

  Future<void> _loadStandings(String league, {required bool notify}) async {
    _standings = await _remote.getStandings(league);
    if (notify) notifyListeners();
  }
}
