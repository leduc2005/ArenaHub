import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/network/dio_client.dart';
import '../domain/notification_preferences.dart';
import 'local_notification_service.dart';

class PushMessagingService {
  PushMessagingService(this._client, this._local);

  final DioClient _client;
  final LocalNotificationService _local;
  FirebaseMessaging? _messaging;
  StreamSubscription<String>? _tokenSubscription;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedSubscription;
  NotificationPreferences? _latestPreferences;

  bool get configured => _messaging != null;

  Future<void> initialize() async {
    try {
      await Firebase.initializeApp();
      _messaging = FirebaseMessaging.instance;
      await _messaging!.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      _tokenSubscription = _messaging!.onTokenRefresh.listen((_) => sync());
      _messageSubscription = FirebaseMessaging.onMessage.listen((message) {
        final route = message.data['route'];
        final title = message.notification?.title;
        if (route is String && title != null) {
          _local.showPush(
            title: title,
            body: message.notification?.body ?? '',
            route: route,
          );
        }
      });
      _openedSubscription = FirebaseMessaging.onMessageOpenedApp.listen(_open);
      final initial = await _messaging!.getInitialMessage();
      if (initial != null) _open(initial);
    } catch (_) {
      _messaging = null;
    }
  }

  void _open(RemoteMessage message) {
    final route = message.data['route'];
    if (route is String && route.startsWith('/')) _local.openRoute(route);
  }

  Future<void> sync([NotificationPreferences? preferences]) async {
    if (preferences != null) _latestPreferences = preferences;
    final prefs = _latestPreferences;
    final token = await _messaging?.getToken();
    if (prefs == null || token == null) return;
    try {
      await _client.put(
        '/push-subscriptions',
        data: {'token': token, ...prefs.toJson()},
      );
    } catch (_) {
      // Local preferences stay valid and sync retries on the next change.
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    await _messageSubscription?.cancel();
    await _openedSubscription?.cancel();
  }
}
