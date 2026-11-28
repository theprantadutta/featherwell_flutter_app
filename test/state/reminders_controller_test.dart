import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/services/analytics/analytics_service.dart';
import 'package:featherwell_flutter_app/services/notifications/notification_service.dart';
import 'package:featherwell_flutter_app/state/analytics.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/reminders/reminders_controller.dart';
import 'package:featherwell_flutter_app/state/settings.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class FakeNotifications implements LocalNotifications {
  FakeNotifications({this.allowed = false, this.grant = true});
  bool allowed;
  bool grant;
  int prompts = 0;
  int cancels = 0;
  int settingsOpened = 0;
  List<LocalNote> scheduled = [];

  @override
  Future<void> init(void Function(NoteTap tap) onTap) async {}
  @override
  Future<NoteTap?> launchTap() async => null;
  @override
  Future<bool> enabled() async => allowed;
  @override
  Future<bool> requestPermission() async {
    prompts++;
    allowed = grant;
    return grant;
  }

  @override
  Future<void> replaceAll(List<LocalNote> notes) async => scheduled = notes;
  @override
  Future<void> showNow({required String title, required String body, required NoteTap tap}) async {}
  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled = [];
  }

  @override
  Future<void> openSystemSettings() async => settingsOpened++;
}

void main() {
  final morning = DateTime(2026, 11, 28, 10);

  (ProviderContainer, FakeNotifications, RecordingAnalytics) setUpContainer({
    AppSnapshot snapshot = const AppSnapshot(),
    FakeNotifications? notes,
  }) {
    final fake = notes ?? FakeNotifications();
    final analytics = RecordingAnalytics();
    final c = ProviderContainer(overrides: [
      appStoreProvider.overrideWithValue(MemoryAppStore(snapshot)),
      notificationsProvider.overrideWithValue(fake),
      analyticsProvider.overrideWithValue(analytics),
    ]);
    addTearDown(c.dispose);
    return (c, fake, analytics);
  }

  group('soft ask', () {
    test('due at first; "Not now" waits 7 days; a second "Not now" ends it', () async {
      final (c, fake, analytics) = setUpContainer();
      final r = c.read(remindersProvider);
      expect(r.askDue(morning), isTrue);
      await r.answerAsk(accepted: false, source: 'three_stars', now: morning);
      expect(fake.prompts, 0);
      expect(analytics.events.last.$1, 'notification_permission');
      expect(analytics.events.last.$2['outcome'], 'later');
      expect(r.askDue(morning.add(const Duration(days: 6))), isFalse);
      final later = morning.add(const Duration(days: 7));
      expect(r.askDue(later), isTrue);
      await r.answerAsk(accepted: false, source: 'daily_song', now: later);
      expect(r.askDue(later.add(const Duration(days: 60))), isFalse);
    });

    test('"Remind me" shows the OS prompt once and schedules', () async {
      final (c, fake, analytics) = setUpContainer();
      final r = c.read(remindersProvider);
      expect(await r.answerAsk(accepted: true, source: 'three_stars', now: morning), isTrue);
      expect(fake.prompts, 1);
      expect(analytics.events.last.$2['outcome'], 'granted');
      expect(fake.scheduled, isNotEmpty);
      expect(r.askDue(morning.add(const Duration(days: 30))), isFalse);
    });

    test('a denied OS prompt is logged and never asked again', () async {
      final (c, fake, analytics) = setUpContainer(notes: FakeNotifications(grant: false));
      final r = c.read(remindersProvider);
      expect(await r.answerAsk(accepted: true, source: 'daily_song', now: morning), isFalse);
      expect(analytics.events.last.$2['outcome'], 'denied');
      expect(fake.scheduled, isEmpty);
      expect(r.askDue(morning.add(const Duration(days: 30))), isFalse);
    });
  });

  group('schedule', () {
    test('nothing without the OS permission or with the toggle off', () async {
      final (c, fake, _) = setUpContainer();
      await c.read(remindersProvider).reschedule(now: morning);
      expect(fake.scheduled, isEmpty);
      fake.allowed = true;
      c.read(settingsProvider.notifier).update((s) => s.copyWith(reminders: false));
      await c.read(remindersProvider).reschedule(now: morning);
      expect(fake.scheduled, isEmpty);
      expect(fake.cancels, greaterThan(0));
    });

    test("install day schedules tomorrow's day-1 reminder to Home", () async {
      final (c, fake, _) = setUpContainer(
        notes: FakeNotifications(allowed: true),
        snapshot: const AppSnapshot(giftsClaimed: {'install:2026-11-28'}),
      );
      await c.read(remindersProvider).reschedule(now: morning);
      final first = fake.scheduled.first;
      expect(first.type, 'day_one');
      expect(first.screen, 'home');
      expect(first.at, DateTime(2026, 11, 29, 18, 30));
      expect(first.title, 'Your birds miss you');
      expect(fake.scheduled.length, lessThanOrEqualTo(8));
    });

    test("playing today's Daily Song cancels today's reminder", () async {
      final levels = {for (var i = 1; i <= 15; i++) i: const LevelRecord(stars: 3, bestMoves: 10, levelSetVersion: 1)};
      final unplayed = AppSnapshot(levels: levels, giftsClaimed: const {'install:2026-11-01'});
      final (c, fake, _) = setUpContainer(notes: FakeNotifications(allowed: true), snapshot: unplayed);
      await c.read(remindersProvider).reschedule(now: morning);
      expect(fake.scheduled.first.type, 'daily_song');
      expect(fake.scheduled.first.at, DateTime(2026, 11, 28, 18, 30));

      final played = AppSnapshot(
        levels: levels,
        giftsClaimed: const {'install:2026-11-01'},
        dailies: {
          '2026-11-28': DailyRecord(
            puzzleId: '2026-11-28',
            moves: 30,
            durationMs: 60000,
            arrangement: const [(Species.robin, 0)],
            completedAt: morning,
          ),
        },
      );
      final (c2, fake2, _) = setUpContainer(notes: FakeNotifications(allowed: true), snapshot: played);
      await c2.read(remindersProvider).reschedule(now: morning);
      expect(fake2.scheduled.any((n) => n.at.day == 28), isFalse);
    });
  });

  group('Settings toggle', () {
    test('off cancels everything', () async {
      final (c, fake, _) = setUpContainer(notes: FakeNotifications(allowed: true));
      expect(await c.read(remindersProvider).setEnabled(false), isTrue);
      expect(c.read(settingsProvider).reminders, isFalse);
      expect(fake.cancels, 1);
    });

    test('on without permission prompts once, then opens system settings', () async {
      final (c, fake, _) = setUpContainer(notes: FakeNotifications(grant: false));
      expect(await c.read(remindersProvider).setEnabled(true), isFalse);
      expect(fake.prompts, 1);
      expect(fake.settingsOpened, 1);
      expect(await c.read(remindersProvider).setEnabled(true), isFalse);
      expect(fake.prompts, 1, reason: 'the OS prompt shows only once');
      expect(fake.settingsOpened, 2);
    });
  });

  test('Delete my data cancels reminders', () async {
    final (c, fake, _) = setUpContainer(notes: FakeNotifications(allowed: true));
    c.read(giftsProvider.notifier).claim('reminder-ask-done', 0);
    await c.read(remindersProvider).cancelAll();
    expect(fake.cancels, 1);
  });
}
