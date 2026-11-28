import 'package:featherwell_flutter_app/state/reminders/reminder_plan.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final morning = DateTime(2026, 11, 28, 10);

  List<PlannedReminder> plan({
    DateTime? now,
    DateTime? installDay,
    bool unlocked = true,
    bool playedToday = false,
    int streak = 0,
  }) =>
      ReminderPlan.plan(
        now: now ?? morning,
        installDay: installDay ?? DateTime(2026, 11, 1),
        dailyUnlocked: unlocked,
        playedToday: playedToday,
        streak: streak,
      );

  test('fade: first 3 days, every 3rd to day 14, weekly to 30, then none', () {
    final days = [for (var d = 0; d <= 40; d++) if (ReminderPlan.fadeAllows(d)) d];
    expect(days, [1, 2, 3, 6, 9, 12, 21, 28]);
  });

  test('never more than 3 in any 7-day window', () {
    final r = plan();
    for (final a in r) {
      final window = r.where((b) => b.dayOffset >= a.dayOffset && b.dayOffset - a.dayOffset < 7);
      expect(window.length, lessThanOrEqualTo(3), reason: '$r');
    }
    expect(r.last.dayOffset, lessThanOrEqualTo(30));
  });

  test("today's Daily Song reminder at 18:30 when unplayed, none once played", () {
    final unplayed = plan();
    expect(unplayed.first.dayOffset, 0);
    expect(unplayed.first.at, DateTime(2026, 11, 28, 18, 30));
    expect(unplayed.first.kind, ReminderKind.daily);
    expect(unplayed.first.screen, 'daily');
    expect(plan(playedToday: true).any((r) => r.dayOffset == 0), isFalse);
  });

  test('no reminder for today once 18:30 has passed', () {
    expect(plan(now: DateTime(2026, 11, 28, 18, 40)).any((r) => r.dayOffset == 0), isFalse);
  });

  test('a streak of 3+ at risk tonight becomes a 19:30 streak reminder', () {
    final r = plan(streak: 4).first;
    expect(r.kind, ReminderKind.streak);
    expect(r.streak, 4);
    expect(r.at, DateTime(2026, 11, 28, 19, 30));
    expect(plan(streak: 2).first.kind, ReminderKind.daily);
  });

  test('played today with a streak: tomorrow evening warns the streak ends', () {
    final r = plan(playedToday: true, streak: 5).first;
    expect(r.dayOffset, 1);
    expect(r.kind, ReminderKind.streak);
    expect(r.at, DateTime(2026, 11, 29, 19, 30));
  });

  test('install day: tomorrow is the day-1 reminder to Home', () {
    final r = plan(installDay: DateTime(2026, 11, 28), unlocked: false).first;
    expect(r.dayOffset, 1);
    expect(r.kind, ReminderKind.dayOne);
    expect(r.screen, 'home');
    expect(r.at, DateTime(2026, 11, 29, 18, 30));
  });

  test('before the Daily Song unlocks: come-back reminders, nothing today', () {
    final r = plan(unlocked: false);
    expect(r.every((x) => x.kind == ReminderKind.comeBack), isTrue);
    expect(r.any((x) => x.dayOffset == 0), isFalse);
  });
}
