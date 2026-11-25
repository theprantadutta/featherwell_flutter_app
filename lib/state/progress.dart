import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/levels/onboarding_levels.dart';
import '../engine/model/level.dart';

final class Progress {
  const Progress({this.current = 1, this.stars = const {}});

  final int current;
  final Map<int, int> stars;

  LevelDef get currentLevel => levelById(current);
}

LevelDef levelById(int id) =>
    onboardingLevels[(id - 1) % onboardingLevels.length].toLevel();

/// In-memory for the vertical slice; persisted with Drift in Phase 7.
class ProgressNotifier extends Notifier<Progress> {
  @override
  Progress build() => const Progress();

  void complete(int levelId, int stars) {
    final best = state.stars[levelId] ?? 0;
    state = Progress(
      current: levelId + 1 > onboardingLevels.length ? 1 : levelId + 1,
      stars: {...state.stars, levelId: stars > best ? stars : best},
    );
  }

  void goTo(int levelId) =>
      state = Progress(current: levelId, stars: state.stars);
}

final progressProvider =
    NotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
