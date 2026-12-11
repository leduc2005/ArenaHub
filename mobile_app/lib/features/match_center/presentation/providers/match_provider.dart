import 'package:flutter/material.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/match_entity.dart';
import '../../domain/repositories/match_repository.dart';
import '../../domain/usecases/match_usecases.dart';

class MatchProvider extends ChangeNotifier {
  MatchProvider({required this.repository, required this.getMatchesUseCase}) {
    final today = arenaTodayDate();
    _selectedDate = today;
    _setWindowAround(today);
  }

  final MatchRepository repository;
  final GetMatchesUseCase getMatchesUseCase;

  static const sportLabels = ['Tất cả', 'Bóng đá', 'Esports'];
  static const esportsGameLabels = [
    'Tất cả game',
    'LMHT',
    'Valorant',
    'Liên Quân',
  ];
  static const statusMap = {
    'Tất cả': '',
    'Đang diễn ra': 'LIVE',
    'Sắp diễn ra': 'UPCOMING',
    'Kết quả': 'FINISHED',
  };

  late DateTime _dateFrom;
  late DateTime _dateTo;
  late DateTime _selectedDate;
  String _sport = sportLabels[0];
  String _game = esportsGameLabels[0];
  String _status = statusMap.keys.first;
  String _league = 'Tất cả giải đấu';
  bool _rollingWindow = true;
  List<MatchEntity> _allMatches = const [];
  bool _loading = false;
  bool _offline = false;
  String? _error;
  int _sequence = 0;

  DateTime get dateFrom => _dateFrom;
  DateTime get dateTo => _dateTo;
  DateTime get selectedDate => _selectedDate;
  bool get isRollingWindow => _rollingWindow;
  DateTimeRange get dateRange => DateTimeRange(start: _dateFrom, end: _dateTo);
  bool get isMultiDay =>
      _dateFrom.year != _dateTo.year ||
      _dateFrom.month != _dateTo.month ||
      _dateFrom.day != _dateTo.day;

  bool get isTodaySingleDay {
    final today = arenaTodayDate();
    return _sameDay(_selectedDate, today);
  }

  String get dateRangeLabel {
    if (isTodaySingleDay) {
      return 'Hôm nay · ${formatShortViDate(_selectedDate)}';
    }
    return formatViDayHeader(formatIsoDate(_selectedDate));
  }

  String get loadedRangeLabel =>
      'Đã tải ${formatShortViDate(_dateFrom, includeYear: true)} – '
      '${formatShortViDate(_dateTo, includeYear: true)}';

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
    final selectedKey = formatIsoDate(_selectedDate);
    return _allMatches.where((m) {
      if (arenaDateKey(m.startTime?.toIso8601String()) != selectedKey) {
        return false;
      }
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

  String get activeLeague =>
      availableLeagues.contains(_league) ? _league : availableLeagues.first;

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

  bool get hasOpenLigaData =>
      _allMatches.any((match) => match.source == 'OpenLigaDB');

  void selectDate(DateTime value) {
    final normalized = DateTime(value.year, value.month, value.day);
    final earliest = archiveStartDate;
    final latest = currentSeasonEndDate(normalized);
    final date = normalized.isBefore(earliest)
        ? earliest
        : normalized.isAfter(latest)
        ? latest
        : normalized;
    final alreadyLoaded = !date.isBefore(_dateFrom) && !date.isAfter(_dateTo);
    _selectedDate = date;
    _rollingWindow = _sameDay(date, arenaTodayDate());
    _league = 'Tất cả giải đấu';
    if (alreadyLoaded) {
      notifyListeners();
    } else {
      _setWindowAround(date);
      loadMatches();
    }
  }

  void selectPreviousDay() =>
      selectDate(_selectedDate.subtract(const Duration(days: 1)));

  void selectNextDay() =>
      selectDate(_selectedDate.add(const Duration(days: 1)));

  void resetToToday() {
    _rollingWindow = true;
    final today = arenaTodayDate();
    _selectedDate = today;
    _setWindowAround(today);
    _status = statusMap.keys.first;
    _league = 'Tất cả giải đấu';
    loadMatches();
  }

  void _setWindowAround(DateTime center) {
    final earliest = archiveStartDate;
    final latest = currentSeasonEndDate(center);
    final requestedFrom = center.subtract(const Duration(days: 30));
    final requestedTo = center.add(const Duration(days: 30));
    _dateFrom = requestedFrom.isBefore(earliest) ? earliest : requestedFrom;
    _dateTo = requestedTo.isAfter(latest) ? latest : requestedTo;
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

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
    if (_rollingWindow) {
      final today = arenaTodayDate();
      _selectedDate = today;
      _setWindowAround(today);
    }
    final run = ++_sequence;
    final fromStr = formatIsoDate(_dateFrom);
    final toStr = formatIsoDate(_dateTo);

    if (!silent) {
      final cached = repository.getCachedMatches(
        dateFrom: fromStr,
        dateTo: toStr,
      );
      _allMatches = cached?.where((match) => !match.simulated).toList() ?? const [];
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
        _allMatches = matches.where((match) => !match.simulated).toList();
        _offline = false;
        _error = null;
      },
    );
    _loading = false;
    notifyListeners();
  }
}
