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
  const DailyState({this.records = const {}});

  /// Collected Daily Songs by puzzle id ('yyyy-MM-dd').
  final Map<String, DailyRecord> records;

  bool playedOn(DateTime localDate) =>
      records.containsKey(dailyPuzzleId(localDate));

  /// Consecutive days played, ending today or yesterday (a streak survives
  /// until a full day is missed).
  int streakOn(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!playedOn(day)) day = day.subtract(const Duration(days: 1));
    var n = 0;
    while (playedOn(day)) {
      n++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return n;
  }
}

class DailyNotifier extends Notifier<DailyState> {
  @override
  DailyState build() =>
      DailyState(records: ref.read(appStoreProvider).snapshot.dailies);

  /// Stores a finished Daily Song and pays feathers (40, plus 100 on every
  /// 7th consecutive day). Replays of the same day pay nothing.
  int complete(DailyRecord record, DateTime today) {
    if (state.records.containsKey(record.puzzleId)) return 0;
    state = DailyState(records: {...state.records, record.puzzleId: record});
    if (!kAutopilot) ref.read(appStoreProvider).saveDaily(record);
    var paid = FeatherRules.daily;
    final streak = state.streakOn(today);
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
