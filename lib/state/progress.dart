import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'autopilot.dart';

final class Progress {
  const Progress({this.current = kAutopilotLevel > 0 ? kAutopilotLevel : 1,
      this.stars = const {}});

  final int current;
  final Map<int, int> stars;
}

/// In-memory for now; persisted with Drift (with the level-set version) in Phase 7.
class ProgressNotifier extends Notifier<Progress> {
  @override
  Progress build() => const Progress();

  void complete(int levelId, int stars, {required int nextId}) {
    final best = state.stars[levelId] ?? 0;
    state = Progress(
      current: nextId,
      stars: {...state.stars, levelId: stars > best ? stars : best},
    );
  }

  void goTo(int levelId) =>
      state = Progress(current: levelId, stars: state.stars);
}

final progressProvider =
    NotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
