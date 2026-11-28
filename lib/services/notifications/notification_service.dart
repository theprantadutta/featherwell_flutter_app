import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// One local notification to schedule.
final class LocalNote {
  const LocalNote({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
    required this.screen,
    required this.type,
  });

  final int id;
  final DateTime at;
  final String title;
  final String body;

  /// Where a tap lands ('daily' or 'home'); never a `route` key.
  final String screen;

  /// Reminder kind, for `push_opened`.
  final String type;
}

/// A tapped notification's target.
final class NoteTap {
  const NoteTap({required this.screen, required this.type});
  final String screen;
  final String type;

  static NoteTap? decode(String? payload) {
    if (payload == null || payload.isEmpty) return null;
    try {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return NoteTap(screen: map['screen'] as String? ?? 'home', type: map['type'] as String? ?? 'local');
    } on Object {
      return null;
    }
  }
}

/// Local reminders: permission, scheduling, taps. Push (FCM) arrives with the backend.
abstract interface class LocalNotifications {
  /// Taps while running; [launchTap] covers a cold start from a notification.
  Future<void> init(void Function(NoteTap tap) onTap);
  Future<NoteTap?> launchTap();
  Future<bool> enabled();

  /// Shows the OS prompt (Android 13+, iOS); true when granted.
  Future<bool> requestPermission();

  /// Replaces every pending reminder with [notes].
  Future<void> replaceAll(List<LocalNote> notes);

  /// Shows one notification right away (a push that arrived while the app is open).
  Future<void> showNow({required String title, required String body, required NoteTap tap});
  Future<void> cancelAll();
  Future<void> openSystemSettings();
}

/// Does nothing: tests, autopilot and platforms without notifications.
final class NoNotifications implements LocalNotifications {
  const NoNotifications();
  @override
  Future<void> init(void Function(NoteTap tap) onTap) async {}
  @override
  Future<NoteTap?> launchTap() async => null;
  @override
  Future<bool> enabled() async => false;
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> replaceAll(List<LocalNote> notes) async {}
  @override
  Future<void> showNow({required String title, required String body, required NoteTap tap}) async {}
  @override
  Future<void> cancelAll() async {}
  @override
  Future<void> openSystemSettings() async {}
}

final class DeviceNotifications implements LocalNotifications {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const _icon = 'ic_stat_featherwell';
  static const _accent = Color(0xFF2E8FE6);
  static const _channelId = 'reminders';
  static const _channelName = 'Reminders';
  static const _channelDescription = 'Daily Song and streak reminders';

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      icon: _icon,
      color: _accent,
    ),
    iOS: DarwinNotificationDetails(),
  );

  @override
  Future<void> init(void Function(NoteTap tap) onTap) async {
    if (_ready) return;
    // Absolute instants via TZDateTime.from, so the zone name is never needed.
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings(_icon),
        // The soft ask decides when to prompt, never initialization.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        final tap = NoteTap.decode(r.payload);
        if (tap != null) onTap(tap);
      },
    );
    await _android?.createNotificationChannel(const AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
    ));
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  @override
  Future<NoteTap?> launchTap() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return NoteTap.decode(details!.notificationResponse?.payload);
    } on Object {
      return null;
    }
  }

  @override
  Future<bool> enabled() async {
    try {
      if (Platform.isAndroid) return await _android?.areNotificationsEnabled() ?? false;
      if (Platform.isIOS) return (await _ios?.checkPermissions())?.isEnabled ?? false;
    } on Object catch (e) {
      debugPrint('Notification permission check failed: $e');
    }
    return false;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      if (Platform.isAndroid) return await _android?.requestNotificationsPermission() ?? false;
      if (Platform.isIOS) {
        return await _ios?.requestPermissions(alert: true, badge: true, sound: true) ?? false;
      }
    } on Object catch (e) {
      debugPrint('Notification permission request failed: $e');
    }
    return false;
  }

  @override
  Future<void> replaceAll(List<LocalNote> notes) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAllPendingNotifications();
      for (final n in notes) {
        await _plugin.zonedSchedule(
          id: n.id,
          title: n.title,
          body: n.body,
          scheduledDate: tz.TZDateTime.from(n.at, tz.local),
          notificationDetails: _details,
          // Exact alarms aren't worth a Play-restricted permission for a reminder.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: jsonEncode({'screen': n.screen, 'type': n.type}),
        );
      }
    } on Object catch (e) {
      debugPrint('Scheduling reminders failed: $e');
    }
  }

  @override
  Future<void> showNow({required String title, required String body, required NoteTap tap}) async {
    if (!_ready || (title.isEmpty && body.isEmpty)) return;
    try {
      await _plugin.show(
        id: 9000,
        title: title,
        body: body,
        notificationDetails: _details,
        payload: jsonEncode({'screen': tap.screen, 'type': tap.type}),
      );
    } on Object catch (e) {
      debugPrint('Showing a push failed: $e');
    }
  }

  @override
  Future<void> cancelAll() async {
    if (!_ready) return;
    try {
      await _plugin.cancelAll();
    } on Object catch (e) {
      debugPrint('Canceling reminders failed: $e');
    }
  }

  @override
  Future<void> openSystemSettings() =>
      AppSettings.openAppSettings(type: AppSettingsType.notification);
}
