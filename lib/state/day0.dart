import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/analytics/game_events.dart';
import 'analytics.dart';
import '../data/levels/level_repository.dart';
import 'economy.dart';

/// Levels completed on the install day: day-0 depth predicts D1 retention.
/// Stored as gift flags (`install:DATE`, `day0:LEVEL`) and sent once, later.
final class Day0Tracker {
  Day0Tracker(this._ref);
  final Ref _ref;

  static const _installPrefix = 'install:';
  static const _levelPrefix = 'day0:';
  static const _sent = 'day0-sent';

  String? _installDay(Set<String> flags) {
    for (final f in flags) {
      if (f.startsWith(_installPrefix)) return f.substring(_installPrefix.length);
    }
    return null;
  }

  /// At every level start: remember the install day, or report day 0 once it's over.
  void onLevelStart(DateTime now) {
    final gifts = _ref.read(giftsProvider.notifier);
    final flags = _ref.read(giftsProvider);
    final today = dailyPuzzleId(now);
    final installDay = _installDay(flags);
    if (installDay == null) {
      gifts.claim('$_installPrefix$today', 0);
    } else if (installDay != today && !flags.contains(_sent)) {
      final levels = flags.where((f) => f.startsWith(_levelPrefix)).length;
      gifts.claim(_sent, 0);
      unawaited(_ref.read(analyticsProvider).day0Levels(levels: levels));
    }
  }

  void onLevelComplete(int levelId, DateTime now) {
    final flags = _ref.read(giftsProvider);
    if (_installDay(flags) != dailyPuzzleId(now)) return;
    _ref.read(giftsProvider.notifier).claim('$_levelPrefix$levelId', 0);
  }
}

final day0Provider = Provider<Day0Tracker>(Day0Tracker.new);
