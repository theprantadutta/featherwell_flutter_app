import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/analytics/game_events.dart';
import '../../services/notifications/notification_service.dart';
import '../analytics.dart';
import '../autopilot.dart';
import '../daily.dart';
import '../economy.dart';
import '../progress.dart';
import '../settings.dart';
import 'reminder_plan.dart';

/// Debug/profile only: `--dart-define=REMINDER_TEST_IN=30` adds a Daily Song reminder 30 s out.
const kReminderTestSeconds =
    bool.fromEnvironment('dart.vm.product') ? 0 : int.fromEnvironment('REMINDER_TEST_IN');

/// Overridden in main.dart with [DeviceNotifications].
final notificationsProvider = Provider<LocalNotifications>((ref) => const NoNotifications());

/// Local reminders: the soft permission ask, the Settings toggle and the
/// rare, fading schedule ([ReminderPlan]). Replanned on every open and completion.
final class RemindersController {
  RemindersController(this._ref);
  final Ref _ref;

  static const _declinedPrefix = 'reminder-ask-later:';
  static const _askDone = 'reminder-ask-done';
  static const _installPrefix = 'install:';
  static const _retryAfter = Duration(days: 7);
  static const _firstId = 100;

  LocalNotifications get _notes => _ref.read(notificationsProvider);

  /// The soft ask, at a good moment: never twice, a second time only 7 days
  /// after a "Not now", never after that or once the OS prompt was answered.
  bool askDue(DateTime now) {
    if (kAutopilot) return false;
    final flags = _ref.read(giftsProvider);
    if (flags.contains(_askDone)) return false;
    final declines = [
      for (final f in flags)
        if (f.startsWith(_declinedPrefix)) DateTime.tryParse(f.substring(_declinedPrefix.length)),
    ].nonNulls.toList()
      ..sort();
    if (declines.isEmpty) return true;
    if (declines.length >= 2) return false;
    return !now.isBefore(declines.first.add(_retryAfter));
  }

  /// Runs when the OS permission is granted (server pushes register then).
  final List<void Function()> onGranted = [];

  /// "Remind me" shows the OS prompt; "Not now" waits at least 7 days.
  Future<bool> answerAsk({required bool accepted, required String source, DateTime? now}) async {
    final when = now ?? DateTime.now();
    final gifts = _ref.read(giftsProvider.notifier);
    final analytics = _ref.read(analyticsProvider);
    if (!accepted) {
      gifts.claim('$_declinedPrefix${when.toIso8601String()}', 0);
      unawaited(analytics.notificationPermission(outcome: 'later', source: source));
      return false;
    }
    gifts.claim(_askDone, 0);
    final granted = await _notes.requestPermission();
    unawaited(analytics.notificationPermission(outcome: granted ? 'granted' : 'denied', source: source));
    if (granted) {
      _ref.read(settingsProvider.notifier).update((s) => s.copyWith(reminders: true));
      for (final f in onGranted) {
        f();
      }
      await reschedule(now: when);
    }
    return granted;
  }

  /// The Settings toggle. Turning it on without the OS permission prompts
  /// once, then sends the player to the system settings; returns false then.
  Future<bool> setEnabled(bool on) async {
    _ref.read(settingsProvider.notifier).update((s) => s.copyWith(reminders: on));
    if (!on) {
      await _notes.cancelAll();
      return true;
    }
    var allowed = await _notes.enabled();
    if (!allowed) {
      final flags = _ref.read(giftsProvider);
      if (!flags.contains(_askDone)) {
        _ref.read(giftsProvider.notifier).claim(_askDone, 0);
        allowed = await _notes.requestPermission();
        unawaited(_ref.read(analyticsProvider).notificationPermission(
            outcome: allowed ? 'granted' : 'denied', source: 'settings'));
      }
      if (!allowed) {
        await _notes.openSystemSettings();
        return false;
      }
    }
    for (final f in onGranted) {
      f();
    }
    await reschedule();
    return true;
  }

  /// Replaces every pending reminder with the current plan.
  Future<void> reschedule({DateTime? now}) async {
    if (kAutopilot) return;
    final when = now ?? DateTime.now();
    if (!_ref.read(settingsProvider).reminders || !await _notes.enabled()) {
      await _notes.cancelAll();
      return;
    }
    final daily = _ref.read(dailyProvider);
    final progress = _ref.read(progressProvider);
    final plan = ReminderPlan.plan(
      now: when,
      installDay: _installDay(),
      dailyUnlocked: progress.dailyUnlocked,
      playedToday: daily.playedOn(when),
      streak: daily.streakOn(when),
    );
    final l10n = _strings();
    await _notes.replaceAll([
      for (final r in plan) _note(r, l10n, progress.current),
      if (kReminderTestSeconds > 0)
        LocalNote(
          id: 99,
          at: when.add(const Duration(seconds: kReminderTestSeconds)),
          title: l10n.reminderDailyTitle,
          body: l10n.reminderDailyBody1,
          screen: 'daily',
          type: 'daily_song',
        ),
    ]);
  }

  /// Delete my data: nothing stays scheduled.
  Future<void> cancelAll() => _notes.cancelAll();

  DateTime? _installDay() {
    for (final f in _ref.read(giftsProvider)) {
      if (f.startsWith(_installPrefix)) return DateTime.tryParse(f.substring(_installPrefix.length));
    }
    return null;
  }

  LocalNote _note(PlannedReminder r, AppLocalizations l, int level) {
    final pick = (_dayOfYear(r.at) + r.kind.index) % 3;
    final (title, body) = switch (r.kind) {
      ReminderKind.dayOne => (
          l.reminderDayOneTitle,
          [l.reminderDayOneBody1, l.reminderDayOneBody2, l.reminderDayOneBody3][pick],
        ),
      ReminderKind.comeBack => (
          l.reminderComeBackTitle,
          [l.reminderComeBackBody1(level), l.reminderComeBackBody2, l.reminderComeBackBody3][pick],
        ),
      ReminderKind.daily => (
          l.reminderDailyTitle,
          [l.reminderDailyBody1, l.reminderDailyBody2, l.reminderDailyBody3][pick],
        ),
      ReminderKind.streak => (
          l.reminderStreakTitle(r.streak),
          [l.reminderStreakBody1, l.reminderStreakBody2][pick % 2],
        ),
    };
    return LocalNote(
      id: _firstId + r.dayOffset,
      at: r.at,
      title: title,
      body: body,
      screen: r.screen,
      type: switch (r.kind) {
        ReminderKind.dayOne => 'day_one',
        ReminderKind.comeBack => 'come_back',
        ReminderKind.daily => 'daily_song',
        ReminderKind.streak => 'streak',
      },
    );
  }

  static int _dayOfYear(DateTime d) => d.difference(DateTime(d.year)).inDays;

  static AppLocalizations _strings() {
    // The same pick the app makes: the first of the player's languages we have.
    final ours = {for (final l in AppLocalizations.supportedLocales) l.languageCode};
    for (final device in PlatformDispatcher.instance.locales) {
      if (ours.contains(device.languageCode)) return lookupAppLocalizations(Locale(device.languageCode));
    }
    return lookupAppLocalizations(const Locale('en'));
  }
}

final remindersProvider = Provider<RemindersController>(RemindersController.new);
