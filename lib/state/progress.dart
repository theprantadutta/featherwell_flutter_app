import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/levels/onboarding_levels.dart';
import '../data/levels/showcase_levels.dart';
import 'autopilot.dart';
import '../engine/model/level.dart';

final class Progress {
  const Progress({this.current = kAutopilotLevel > 0 ? kAutopilotLevel : 1,
      this.stars = const {}});

  final int current;
  final Map<int, int> stars;

  LevelDef get currentLevel => levelById(current);
}

LevelDef levelById(int id) {
  for (final l in showcaseLevels) {
    if (l.id == id) return l.toLevel();
  }
  return onboardingLevels[(id - 1) % onboardingLevels.length].toLevel();
}

/// The level after [id]; showcase levels cycle among themselves.
int nextLevelId(int id) {
  final showcase = showcaseLevels.indexWhere((l) => l.id == id);
  if (showcase >= 0) return showcaseLevels[(showcase + 1) % showcaseLevels.length].id;
  return id + 1 > onboardingLevels.length ? 1 : id + 1;
}

/// In-memory for the vertical slice; persisted with Drift in Phase 7.
class ProgressNotifier extends Notifier<Progress> {
  @override
  Progress build() => const Progress();

  void complete(int levelId, int stars) {
    final best = state.stars[levelId] ?? 0;
    state = Progress(
      current: nextLevelId(levelId),
      stars: {...state.stars, levelId: stars > best ? stars : best},
    );
  }

  void goTo(int levelId) =>
      state = Progress(current: levelId, stars: state.stars);
}

final progressProvider =
    NotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
