import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import '../notifications/notification_service.dart';

/// A push that arrived while the app was open.
final class ForegroundPush {
  const ForegroundPush({required this.title, required this.body, required this.tap});
  final String title;
  final String body;
  final NoteTap tap;
}

/// FCM behind an interface tests can fake. Permission is never requested here:
/// the reminders soft ask owns that.
abstract interface class PushMessaging {
  Future<bool> authorized();
  Future<String?> token();
  Stream<String> get tokenRefreshes;
  Stream<ForegroundPush> get foreground;
  Stream<NoteTap> get taps;
  Future<NoteTap?> launchTap();
}

final class NoPush implements PushMessaging {
  const NoPush();
  @override
  Future<bool> authorized() async => false;
  @override
  Future<String?> token() async => null;
  @override
  Stream<String> get tokenRefreshes => const Stream.empty();
  @override
  Stream<ForegroundPush> get foreground => const Stream.empty();
  @override
  Stream<NoteTap> get taps => const Stream.empty();
  @override
  Future<NoteTap?> launchTap() async => null;
}

/// Data payload `{screen, type}`; never a `route` key.
NoteTap tapFrom(RemoteMessage m) =>
    NoteTap(screen: m.data['screen'] as String? ?? 'home', type: m.data['type'] as String? ?? 'push');

final class FirebasePush implements PushMessaging {
  FirebaseMessaging get _fcm => FirebaseMessaging.instance;

  @override
  Future<bool> authorized() async {
    try {
      final s = await _fcm.getNotificationSettings();
      return s.authorizationStatus == AuthorizationStatus.authorized ||
          s.authorizationStatus == AuthorizationStatus.provisional;
    } on Object {
      return false;
    }
  }

  @override
  Future<String?> token() async {
    try {
      // The API's Admin SDK sends to registration tokens; register()/onRegistered yields an FID instead.
      // ignore: deprecated_member_use
      return await _fcm.getToken();
    } on Object {
      return null;
    }
  }

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenRefreshes => _fcm.onTokenRefresh;

  @override
  Stream<ForegroundPush> get foreground => FirebaseMessaging.onMessage.map((m) => ForegroundPush(
        title: m.notification?.title ?? '',
        body: m.notification?.body ?? '',
        tap: tapFrom(m),
      ));

  @override
  Stream<NoteTap> get taps => FirebaseMessaging.onMessageOpenedApp.map(tapFrom);

  @override
  Future<NoteTap?> launchTap() async {
    try {
      final m = await _fcm.getInitialMessage();
      return m == null ? null : tapFrom(m);
    } on Object {
      return null;
    }
  }
}
