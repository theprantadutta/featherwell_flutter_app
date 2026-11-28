/// What a local reminder is about; each opens its own screen.
enum ReminderKind {
  /// The day after install: come back to your birds.
  dayOne,

  /// Today's Daily Song is ready (level 15+).
  daily,

  /// Before the Daily Song unlocks: your next level is waiting.
  comeBack,

  /// A streak of 3+ ends tonight.
  streak,
}

final class PlannedReminder {
  const PlannedReminder({
    required this.dayOffset,
    required this.at,
    required this.kind,
    this.streak = 0,
  });

  /// Days after today (0 = today); also the notification slot.
  final int dayOffset;
  final DateTime at;
  final ReminderKind kind;

  /// The streak a [ReminderKind.streak] reminder names.
  final int streak;

  /// Where a tap lands: the Daily Song screen or Home.
  String get screen => switch (kind) {
        ReminderKind.daily || ReminderKind.streak => 'daily',
        ReminderKind.dayOne || ReminderKind.comeBack => 'home',
      };

  @override
  String toString() => 'PlannedReminder($dayOffset, $at, $kind, $streak)';
}

/// Local reminders, rare and fading (at most 3 a week; too many drives players
/// away). Replanned on every open and completion, so day offsets are
/// also "days away".
abstract final class ReminderPlan {
  static const maxPerWeek = 3;
  static const lastDay = 30;
  static const dailyHour = 18;
  static const dailyMinute = 30;
  static const streakHour = 19;
  static const streakMinute = 30;
  static const minStreak = 3;

  /// Days away that get a reminder: the first 3, then every 3rd to day 14,
  /// then weekly to day 30, then nothing.
  static bool fadeAllows(int offset) {
    if (offset <= 0 || offset > lastDay) return false;
    if (offset <= 3) return true;
    if (offset <= 14) return (offset - 3) % 3 == 0;
    return (offset - 14) % 7 == 0;
  }

  /// [streak] is the current streak (ending today, or yesterday while today
  /// is unplayed); [installDay] is the local date of the first session.
  static List<PlannedReminder> plan({
    required DateTime now,
    required DateTime? installDay,
    required bool dailyUnlocked,
    required bool playedToday,
    required int streak,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final firstDay = installDay != null &&
        DateTime(installDay.year, installDay.month, installDay.day) == today;
    final candidates = <PlannedReminder>[];

    if (dailyUnlocked && !playedToday) {
      final atRisk = streak >= minStreak;
      final at = atRisk ? _at(today, 0, streakHour, streakMinute) : _at(today, 0, dailyHour, dailyMinute);
      if (at.isAfter(now.add(const Duration(minutes: 5)))) {
        candidates.add(PlannedReminder(
          dayOffset: 0,
          at: at,
          kind: atRisk ? ReminderKind.streak : ReminderKind.daily,
          streak: atRisk ? streak : 0,
        ));
      }
    }

    for (var offset = 1; offset <= lastDay; offset++) {
      if (!fadeAllows(offset)) continue;
      if (offset == 1 && firstDay) {
        candidates.add(PlannedReminder(
            dayOffset: 1, at: _at(today, 1, dailyHour, dailyMinute), kind: ReminderKind.dayOne));
      } else if (offset == 1 && dailyUnlocked && playedToday && streak >= minStreak) {
        candidates.add(PlannedReminder(
            dayOffset: 1,
            at: _at(today, 1, streakHour, streakMinute),
            kind: ReminderKind.streak,
            streak: streak));
      } else {
        candidates.add(PlannedReminder(
          dayOffset: offset,
          at: _at(today, offset, dailyHour, dailyMinute),
          kind: dailyUnlocked ? ReminderKind.daily : ReminderKind.comeBack,
        ));
      }
    }

    // At most 3 in any 7-day window.
    final kept = <PlannedReminder>[];
    for (final r in candidates) {
      final recent = kept.where((k) => r.dayOffset - k.dayOffset < 7).length;
      if (recent < maxPerWeek) kept.add(r);
    }
    return kept;
  }

  static DateTime _at(DateTime today, int offset, int hour, int minute) =>
      DateTime(today.year, today.month, today.day + offset, hour, minute);
}
