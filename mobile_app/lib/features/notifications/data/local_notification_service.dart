import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../match_center/domain/entities/match_entity.dart';

class LocalNotificationService {
  LocalNotificationService();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _openedRoutes = StreamController.broadcast();
  String? _pendingRoute;

  Stream<String> get openedRoutes => _openedRoutes.stream;

  void openRoute(String route) {
    if (_openedRoutes.hasListener) {
      _openedRoutes.add(route);
    } else {
      _pendingRoute = route;
    }
  }

  String? takePendingRoute() {
    final route = _pendingRoute;
    _pendingRoute = null;
    return route;
  }

  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.startsWith('/')) {
          openRoute(payload);
        }
      },
    );
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'live_updates',
            'Cập nhật trực tiếp',
            description:
                'Bắt đầu trận, bàn thắng, kết thúc, highlight và tin nóng',
            importance: Importance.high,
          ),
        );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final payload = launch?.notificationResponse?.payload;
    if ((launch?.didNotificationLaunchApp ?? false) && payload != null) {
      scheduleMicrotask(() => openRoute(payload));
    }
  }

  Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await android?.requestNotificationsPermission() ??
        await ios?.requestPermissions(alert: true, badge: true, sound: true) ??
        true;
  }

  Future<void> scheduleMatchReminder(
    MatchEntity match, {
    required int minutesBefore,
  }) async {
    final kickoff = match.startTime;
    if (kickoff == null || !match.isUpcoming) return;
    final notifyAt = kickoff.subtract(Duration(minutes: minutesBefore));
    if (!notifyAt.isAfter(DateTime.now())) return;
    await _plugin.zonedSchedule(
      id: reminderId(match.id),
      title: 'Sắp bắt đầu: ${match.homeTeam.name} – ${match.awayTeam.name}',
      body: '$minutesBefore phút nữa · ${match.league}',
      scheduledDate: tz.TZDateTime.from(notifyAt.toUtc(), tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'match_reminders',
          'Nhắc trước trận',
          channelDescription: 'Nhắc các trận của đội và giải đang theo dõi',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: '/match/${Uri.encodeComponent(match.id)}',
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancelMatchReminder(String matchId) =>
      _plugin.cancel(id: reminderId(matchId));

  Future<void> cancelAll() => _plugin.cancelAll();

  Future<void> showPush({
    required String title,
    required String body,
    required String route,
  }) => _plugin.show(
    id: DateTime.now().millisecondsSinceEpoch.remainder(0x7fffffff),
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'live_updates',
        'Cập nhật trực tiếp',
        channelDescription:
            'Bắt đầu trận, bàn thắng, kết thúc, highlight và tin nóng',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    ),
    payload: route,
  );

  int reminderId(String value) {
    var hash = 0x811c9dc5;
    for (final unit in value.codeUnits) {
      hash = (hash ^ unit) * 0x01000193;
      hash &= 0x7fffffff;
    }
    return hash;
  }
}
