import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/repositories/match_repository.dart';
import '../../domain/usecases/match_usecases.dart';

class MatchProvider extends ChangeNotifier {
  MatchProvider({
    required this.repository,
    required this.getMatchesUseCase,
  }) {
    final today = arenaTodayDate();
    _dateFrom = today;
    _dateTo = today;
  }

  final MatchRepository repository;
  final GetMatchesUseCase getMatchesUseCase;

  static const sportLabels = ['Tất cả', 'Bóng đá', 'Esports'];
  static const esportsGameLabels = ['Tất cả game', 'LMHT', 'Valorant', 'Liên Quân'];
  static const statusMap = {
    'Tất cả': '',
    'Đang diễn ra': 'LIVE',
    'Sắp diễn ra': 'UPCOMING',
    'Kết quả': 'FINISHED',
  };

  late DateTime _dateFrom;
  late DateTime _dateTo;
  String _sport = sportLabels[0];
  String _game = esportsGameLabels[0];
  String _status = statusMap.keys.first;
  String _league = 'Tất cả giải đấu';
  List<MatchEntity> _allMatches = const [];
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _sequence = 0;

  DateTime get dateFrom => _dateFrom;
  DateTime get dateTo => _dateTo;
  DateTimeRange get dateRange => DateTimeRange(start: _dateFrom, end: _dateTo);
  bool get isMultiDay =>
      _dateFrom.year != _dateTo.year ||
      _dateFrom.month != _dateTo.month ||
      _dateFrom.day != _dateTo.day;

  bool get isTodaySingleDay {
    final today = arenaTodayDate();
    return !isMultiDay &&
        _dateFrom.year == today.year &&
        _dateFrom.month == today.month &&
        _dateFrom.day == today.day;
  }

  String get dateRangeLabel {
    final today = arenaTodayDate();
    if (isTodaySingleDay) {
      return 'Hôm nay · ${formatShortViDate(_dateFrom)}';
    }
    if (!isMultiDay) {
      return formatShortViDate(_dateFrom, includeYear: _dateFrom.year != today.year);
    }
    final showYear = _dateFrom.year != _dateTo.year || _dateFrom.year != today.year;
    return '${formatShortViDate(_dateFrom, includeYear: showYear)} – ${formatShortViDate(_dateTo, includeYear: showYear)}';
  }

  String get sport => _sport;
  String get game => _game;
  String get status => _status;
  String get league => _league;
  bool get loading => _loading;
  bool get offline => _offline;
  String? get error => _error;
  List<MatchEntity> get allMatches => _allMatches;

  List<MatchEntity> get filteredMatches {
    final sportCode = switch (_sport) {
      'Bóng đá' => 'Football',
      'Esports' => 'Esports',
      _ => '',
    };
    final gameCode = _sport == 'Esports'
        ? switch (_game) {
            'LMHT' => 'LoL',
            'Valorant' => 'Valorant',
            'Liên Quân' => 'AoV',
            _ => '',
          }
        : '';
    final statusCode = statusMap[_status] ?? '';
    return _allMatches.where((m) {
      if (sportCode.isNotEmpty && m.sportType != sportCode) return false;
      if (gameCode.isNotEmpty && m.game != gameCode) return false;
      if (statusCode.isNotEmpty && m.status != statusCode) return false;
      return true;
    }).toList();
  }

  List<String> get availableLeagues => [
        'Tất cả giải đấu',
        ...{for (final m in filteredMatches) m.league},
      ];

  String get activeLeague => availableLeagues.contains(_league)
      ? _league
      : availableLeagues.first;

  List<MatchEntity> get leagueFilteredMatches {
    final currentLeague = activeLeague;
    if (currentLeague == availableLeagues.first) return filteredMatches;
    return filteredMatches.where((m) => m.league == currentLeague).toList();
  }

  Map<String, List<MatchEntity>> get groupedMatches {
    final groups = <String, List<MatchEntity>>{};
    for (final match in leagueFilteredMatches) {
      groups.putIfAbsent(match.league, () => []).add(match);
    }
    return groups;
  }

  Map<String, Map<String, List<MatchEntity>>> get groupedByDayAndLeague {
    final byDay = <String, Map<String, List<MatchEntity>>>{};
    final sorted = [...leagueFilteredMatches]
      ..sort((a, b) {
        final ka = arenaDateKey(a.startTime?.toIso8601String());
        final kb = arenaDateKey(b.startTime?.toIso8601String());
        final dayCmp = ka.compareTo(kb);
        if (dayCmp != 0) return dayCmp;
        if (a.isLive != b.isLive) return a.isLive ? -1 : 1;
        return (a.startTime?.millisecondsSinceEpoch ?? 0)
            .compareTo(b.startTime?.millisecondsSinceEpoch ?? 0);
      });
    for (final match in sorted) {
      final dayKey = arenaDateKey(match.startTime?.toIso8601String());
      final dayMap = byDay.putIfAbsent(dayKey, () => {});
      dayMap.putIfAbsent(match.league, () => []).add(match);
    }
    return byDay;
  }

  bool get hasOpenLigaData =>
      _allMatches.any((match) => match.source == 'OpenLigaDB');

  String? selectDateRange(DateTimeRange range) {
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    final days = end.difference(start).inDays + 1;
    if (days > 31) {
      return 'Vui lòng chọn khoảng thời gian tối đa 31 ngày.';
    }
    _dateFrom = start;
    _dateTo = end;
    _league = 'Tất cả giải đấu';
    loadMatches();
    return null;
  }

  void resetToToday() {
    final today = arenaTodayDate();
    _dateFrom = today;
    _dateTo = today;
    _status = statusMap.keys.first;
    _league = 'Tất cả giải đấu';
    loadMatches();
  }

  void selectSport(String value) {
    _sport = value;
    if (value != 'Esports') _game = esportsGameLabels.first;
    _league = 'Tất cả giải đấu';
    notifyListeners();
  }

  void selectGame(String value) {
    _game = value;
    _league = 'Tất cả giải đấu';
    notifyListeners();
  }

  void selectStatus(String value) {
    _status = value;
    notifyListeners();
  }

  void selectLeague(String value) {
    _league = value;
    notifyListeners();
  }

  Future<void> loadMatches({bool silent = false}) async {
    final run = ++_sequence;
    final fromStr = formatIsoDate(_dateFrom);
    final toStr = formatIsoDate(_dateTo);

    if (!silent) {
      final cached = repository.getCachedMatches(
        dateFrom: fromStr,
        dateTo: toStr,
      );
      _allMatches = cached ?? const [];
      _loading = true;
    }
    _offline = false;
    _error = null;
    notifyListeners();

    final result = await getMatchesUseCase(
      GetMatchesParams(dateFrom: fromStr, dateTo: toStr),
    );
    if (run != _sequence) return;

    result.fold(
      (failure) {
        _offline = failure is OfflineFailure;
        _error = failure.message;
      },
      (matches) {
        _allMatches = matches;
        _offline = false;
        _error = null;
      },
    );
    _loading = false;
    notifyListeners();
  }
}
