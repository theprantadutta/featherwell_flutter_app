import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/levels/level_repository.dart';
import '../services/analytics/game_events.dart';
import 'analytics.dart';
import 'autopilot.dart';
import 'economy.dart';
import 'rules/feathers.dart';
import 'store.dart';

final class DailyState {
  const DailyState({this.records = const {}, this.saved = const {}});

  /// Collected Daily Songs by puzzle id ('yyyy-MM-dd').
  final Map<String, DailyRecord> records;

  /// Missed days kept in the streak by a rewarded "streak saver".
  final Set<String> saved;

  bool playedOn(DateTime localDate) =>
      records.containsKey(dailyPuzzleId(localDate));

  bool _counts(DateTime day) => playedOn(day) || saved.contains(dailyPuzzleId(day));

  /// The streak a saver would keep: today unplayed, yesterday missed, and a
  /// streak ending the day before. 0 when there's nothing to save.
  int saveableStreak(DateTime today) {
    final d = DateTime(today.year, today.month, today.day);
    final yesterday = DateTime(d.year, d.month, d.day - 1);
    if (_counts(d) || _counts(yesterday)) return 0;
    return streakOn(yesterday);
  }

  /// The longest run of consecutive days ever played (or saved).
  int bestStreak() {
    final days = {
      for (final id in {...records.keys, ...saved}) ?DateTime.tryParse(id),
    };
    var best = 0;
    for (final d in days) {
      if (days.contains(DateTime(d.year, d.month, d.day - 1))) continue;
      var n = 0;
      var day = d;
      while (days.contains(day)) {
        n++;
        day = DateTime(day.year, day.month, day.day + 1);
      }
      if (n > best) best = n;
    }
    return best;
  }

  /// Consecutive days played, ending today or yesterday (a streak survives
  /// until a full day is missed).
  int streakOn(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!_counts(day)) day = DateTime(day.year, day.month, day.day - 1);
    var n = 0;
    while (_counts(day)) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }
}

class DailyNotifier extends Notifier<DailyState> {
  @override
  DailyState build() {
    final snapshot = ref.read(appStoreProvider).snapshot;
    return DailyState(records: snapshot.dailies, saved: {
      for (final g in snapshot.giftsClaimed)
        if (g.startsWith(_saverKey)) g.substring(_saverKey.length),
    });
  }

  static const _saverKey = 'streak-saver:';

  /// After a rewarded video: yesterday counts toward the streak.
  void saveStreak(DateTime today) {
    final id = dailyPuzzleId(DateTime(today.year, today.month, today.day - 1));
    ref.read(giftsProvider.notifier).claim('$_saverKey$id', 0);
    state = DailyState(records: state.records, saved: {...state.saved, id});
  }

  /// Stores a finished Daily Song and pays feathers (40, plus 100 on every
  /// 7th consecutive day). Replays of the same day pay nothing.
  int complete(DailyRecord record, DateTime today) {
    if (state.records.containsKey(record.puzzleId)) return 0;
    state = DailyState(records: {...state.records, record.puzzleId: record}, saved: state.saved);
    if (!kAutopilot) ref.read(appStoreProvider).saveDaily(record);
    var paid = FeatherRules.daily;
    final streak = state.streakOn(today);
    if (!kAutopilot) {
      ref.read(appStoreProvider).queueSync('streak', {
        'current': streak,
        'best': state.bestStreak(),
        'last_puzzle_id': record.puzzleId,
      });
    }
    unawaited(ref.read(analyticsProvider).dailyComplete(
        puzzleId: record.puzzleId,
        moves: record.moves,
        seconds: record.durationMs / 1000,
        streak: streak));
    if (streak > 0 && streak % FeatherRules.streakDays == 0) {
      paid += FeatherRules.streakReward;
    }
    ref
        .read(walletProvider.notifier)
        .earn(paid, reason: 'daily', source: record.puzzleId);
    return paid;
  }
}

final dailyProvider =
    NotifierProvider<DailyNotifier, DailyState>(DailyNotifier.new);
