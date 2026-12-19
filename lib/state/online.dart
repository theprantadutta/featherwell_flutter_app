import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/account/account_service.dart';
import '../services/api/api_client.dart';
import '../services/notifications/notification_service.dart';
import '../services/push/push_messaging.dart';
import 'account.dart';
import 'activity.dart';
import 'reminders/reminders_controller.dart';
import 'session.dart';
import 'sync.dart';
import 'tuning.dart';

/// Overridden in main() with FCM; tests and autopilot get none.
final pushProvider = Provider<PushMessaging>((ref) => const NoPush());

/// What the update check found.
sealed class AppUpdate {
  const AppUpdate();
}

final class UpToDate extends AppUpdate {
  const UpToDate();
}

/// Below `latest_build`: a gentle nudge.
final class UpdateAvailable extends AppUpdate {
  const UpdateAvailable(this.message);
  final String? message;
}

/// Below `min_supported_build`: the app must update to keep going.
final class UpdateRequired extends AppUpdate {
  const UpdateRequired(this.message);
  final String? message;
}

class AppUpdateNotifier extends Notifier<AppUpdate> {
  static const _snoozeKey = 'update-notice-snoozed-until';
  static const snooze = Duration(hours: 24);

  @override
  AppUpdate build() => const UpToDate();

  Future<void> check({DateTime? now}) async {
    try {
      final r = await ref.read(apiClientProvider).get('app-release/${Platform.isIOS ? 'ios' : 'android'}', auth: false);
      if (!r.ok) return;
      final info = await PackageInfo.fromPlatform();
      final build = int.tryParse(info.buildNumber) ?? 0;
      final until = DateTime.tryParse(await ref.read(secretStoreProvider).read(_snoozeKey) ?? '');
      state = decide(build, r.json,
          android: Platform.isAndroid, snoozed: until != null && (now ?? DateTime.now()).isBefore(until));
    } on ApiUnavailable {
      return;
    } on Object catch (e) {
      debugPrint('Update check failed: $e');
    }
  }

  /// "Later" on the notice: hidden for 24 hours (device-only).
  Future<void> dismiss({DateTime? now}) async {
    if (state is! UpdateAvailable) return;
    state = const UpToDate();
    final until = (now ?? DateTime.now()).add(snooze);
    await ref.read(secretStoreProvider).write(_snoozeKey, until.toIso8601String());
  }

  /// Below the minimum build: blocked on both platforms. Below the latest: a notice
  /// on iOS only, since Play offers routine updates on Android itself.
  static AppUpdate decide(int build, Map<String, dynamic> json, {bool android = false, bool snoozed = false}) {
    final min = (json['min_supported_build'] as num?)?.toInt() ?? 0;
    final latest = (json['latest_build'] as num?)?.toInt() ?? 0;
    final message = json['message'] as String?;
    if (build < min) return UpdateRequired(message);
    if (!android && !snoozed && build < latest) return UpdateAvailable(message);
    return const UpToDate();
  }
}

final appUpdateProvider = NotifierProvider<AppUpdateNotifier, AppUpdate>(AppUpdateNotifier.new);

/// Wires the session to everything online: cloud save, push tokens, queued account
/// deletion and the update check. Started once from the app root.
final class OnlineCoordinator {
  OnlineCoordinator(this._ref);
  final Ref _ref;
  final List<StreamSubscription<Object?>> _subs = [];
  var _started = false;

  Future<void> start({required void Function(NoteTap) onTap}) async {
    if (_started) return;
    _started = true;
    final session = _ref.read(sessionProvider.notifier);
    session.onOnline.add(() => unawaited(_whenOnline()));
    session.onAccountChanged.add((from, to) async {
      // The anonymous account was promoted in place when the uid didn't change.
      if (from != null && from != to) await _ref.read(syncEngineProvider).seedAccount(to);
      await registerPushToken();
    });
    _ref.read(remindersProvider).onGranted.add(() => unawaited(registerPushToken()));
    final push = _ref.read(pushProvider);
    _subs
      ..add(push.tokenRefreshes.listen((_) => unawaited(registerPushToken())))
      ..add(push.taps.listen(onTap))
      ..add(push.foreground.listen((p) => unawaited(
          _ref.read(notificationsProvider).showNow(title: p.title, body: p.body, tap: p.tap))));
    final launch = await push.launchTap();
    if (launch != null) onTap(launch);
    unawaited(session.start());
    unawaited(_startTuning());
  }

  /// Today is marked before tuning, which needs to know whether this is the first day.
  Future<void> _startTuning() async {
    final activity = _ref.read(activityProvider);
    await activity.opened();
    await _ref.read(tuningProvider.notifier).start();
    await activity.flush();
  }

  Future<void> _markActive() async {
    final activity = _ref.read(activityProvider);
    await activity.opened();
    await activity.flush();
  }

  Future<void> _whenOnline() async {
    if (await _finishPendingDeletion()) return;
    unawaited(_ref.read(appUpdateProvider.notifier).check());
    await registerPushToken();
    await _ref.read(syncEngineProvider).run(forcePull: true);
  }

  /// A deletion queued while offline: retry it, then move to a fresh account. True while
  /// one is still pending or has just finished (the caller skips sync and push).
  Future<bool> _finishPendingDeletion() async {
    if (await _ref.read(secretStoreProvider).read(pendingDeletionKey) == null) return false;
    if (await _ref.read(accountServiceProvider).retryPendingDeletion()) {
      await _ref.read(sessionProvider.notifier).forgetAccount();
    }
    return true;
  }

  /// After a resume: reconnect if needed, upload what's queued, pull if it's been a while.
  Future<void> onResumed() async {
    unawaited(_markActive());
    final session = _ref.read(sessionProvider);
    if (!session.online) {
      await _ref.read(sessionProvider.notifier).start();
      return;
    }
    if (await _finishPendingDeletion()) return;
    await registerPushToken();
    await _ref.read(syncEngineProvider).run();
  }

  /// `POST users/me/push-token` once notifications are allowed (the soft ask decides when).
  Future<void> registerPushToken() async {
    if (!_ref.read(sessionProvider).online) return;
    final push = _ref.read(pushProvider);
    if (!await push.authorized()) return;
    final token = await push.token();
    if (token == null) return;
    String? zone;
    try {
      zone = (await FlutterTimezone.getLocalTimezone()).identifier;
    } on Object {
      zone = null;
    }
    try {
      await _ref.read(apiClientProvider).post('users/me/push-token', {
        'token': token,
        'platform': Platform.isIOS ? 'ios' : 'android',
        'time_zone_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
        'time_zone': ?zone,
      });
    } on ApiUnavailable {
      // Next launch or resume tries again.
    }
  }

  /// Before signing out: stop pushes to this device for the old account.
  Future<void> unregisterPushToken() async {
    final token = await _ref.read(pushProvider).token();
    if (token == null) return;
    try {
      await _ref.read(apiClientProvider).delete('users/me/push-token', body: {'token': token});
    } on ApiUnavailable {
      // The server prunes tokens FCM reports stale.
    }
  }

  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
  }
}

final onlineProvider = Provider<OnlineCoordinator>((ref) {
  final c = OnlineCoordinator(ref);
  ref.onDispose(c.dispose);
  return c;
});
