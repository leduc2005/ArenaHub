import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/storage/hive_service.dart';
import '../../../match_center/domain/entities/match_entity.dart';
import '../../../match_center/data/datasources/match_remote_datasource.dart';
import '../../data/local_notification_service.dart';
import '../../data/push_messaging_service.dart';
import '../../domain/notification_preferences.dart';

class NotificationProvider extends ChangeNotifier {
  NotificationProvider(
    this._hive,
    this._notifications,
    this._push,
    this._matches,
  ) {
    _load();
    unawaited(_push.sync(preferences));
  }

  static const _storageKey = 'smart_notification_preferences';
  final HiveService _hive;
  final LocalNotificationService _notifications;
  final PushMessagingService _push;
  final MatchRemoteDataSource _matches;
  NotificationPreferences preferences = const NotificationPreferences();

  bool get hasFollows =>
      preferences.teams.isNotEmpty || preferences.leagues.isNotEmpty;

  void _load() {
    final raw = _hive.appStateBox.get(_storageKey);
    if (raw is Map) preferences = NotificationPreferences.fromJson(raw);
  }

  Future<void> _save(NotificationPreferences value) async {
    preferences = value;
    await _hive.appStateBox.put(_storageKey, value.toJson());
    unawaited(_push.sync(value));
    notifyListeners();
  }

  Future<bool> ensurePermission() => _notifications.requestPermission();

  Future<void> toggleTeam({
    required String id,
    required String name,
    Iterable<MatchEntity> upcoming = const [],
  }) async {
    final teams = [...preferences.teams];
    final index = teams.indexWhere((item) => item.id == id);
    if (index >= 0) {
      teams.removeAt(index);
      for (final match in upcoming) {
        await _notifications.cancelMatchReminder(match.id);
      }
    } else {
      teams.add(FollowedTeam(id: id, name: name));
      await ensurePermission();
      await schedule(upcoming);
    }
    await _save(preferences.copyWith(teams: teams));
  }

  Future<void> toggleLeague({
    required String slug,
    required String name,
  }) async {
    final leagues = [...preferences.leagues];
    final index = leagues.indexWhere((item) => item.slug == slug);
    if (index >= 0) {
      leagues.removeAt(index);
    } else {
      leagues.add(FollowedLeague(slug: slug, name: name));
      await ensurePermission();
      try {
        final now = DateTime.now();
        final end = now.add(const Duration(days: 60));
        String date(DateTime value) =>
            '${value.year.toString().padLeft(4, '0')}-'
            '${value.month.toString().padLeft(2, '0')}-'
            '${value.day.toString().padLeft(2, '0')}';
        final upcoming = await _matches.getMatches(
          dateFrom: date(now),
          dateTo: date(end),
          status: 'UPCOMING',
          league: name,
        );
        await schedule(upcoming);
      } catch (_) {
        // Push reminders remain available if the schedule cannot be cached now.
      }
    }
    await _save(preferences.copyWith(leagues: leagues));
  }

  Future<void> schedule(Iterable<MatchEntity> matches) async {
    if (!preferences.matchReminder) return;
    for (final match in matches) {
      await _notifications.scheduleMatchReminder(
        match,
        minutesBefore: preferences.reminderMinutes,
      );
    }
  }

  Future<void> setReminderMinutes(int value) async {
    await _save(preferences.copyWith(reminderMinutes: value == 15 ? 15 : 30));
  }

  Future<void> setType(String type, bool enabled) async {
    final next = switch (type) {
      'reminder' => preferences.copyWith(matchReminder: enabled),
      'started' => preferences.copyWith(matchStarted: enabled),
      'goals' => preferences.copyWith(goals: enabled),
      'ended' => preferences.copyWith(matchEnded: enabled),
      'highlights' => preferences.copyWith(highlights: enabled),
      'news' => preferences.copyWith(breakingNews: enabled),
      _ => preferences,
    };
    if (type == 'reminder' && !enabled) await _notifications.cancelAll();
    if (enabled) await ensurePermission();
    await _save(next);
  }
}
