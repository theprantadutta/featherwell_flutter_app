import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'autopilot.dart';
import 'store.dart';

final class Progress {
  const Progress({required this.current, this.levels = const {}});

  /// The level the player is on (the next unplayed one).
  final int current;
  final Map<int, LevelRecord> levels;

  int starsOn(int id) => levels[id]?.stars ?? 0;
  bool completed(int id) => levels.containsKey(id);

  /// Highest campaign level completed (0 if none).
  int get highestCompleted =>
      levels.keys.where((id) => id < 900).fold(0, (a, b) => b > a ? b : a);

  /// The Daily Song unlocks after level 15.
  bool get dailyUnlocked => highestCompleted >= 15;
}

class ProgressNotifier extends Notifier<Progress> {
  @override
  Progress build() {
    final s = ref.read(appStoreProvider).snapshot;
    return Progress(
      current: kAutopilotLevel > 0 ? kAutopilotLevel : s.currentLevel,
      levels: s.levels,
    );
  }

  /// Records a clear (best stars and moves only ever improve) and moves on.
  void complete(int levelId, int stars,
      {required int nextId, int moves = 0, int levelSetVersion = 0}) {
    final old = state.levels[levelId];
    final record = LevelRecord(
      stars: old == null || stars > old.stars ? stars : old.stars,
      bestMoves: old == null || (moves > 0 && moves < old.bestMoves)
          ? moves
          : old.bestMoves,
      levelSetVersion: levelSetVersion,
    );
    // Replaying an earlier level never moves the player backward.
    final current = levelId >= state.current || levelId >= 900 ? nextId : state.current;
    state = Progress(current: current, levels: {...state.levels, levelId: record});
    if (kAutopilot) return;
    final store = ref.read(appStoreProvider);
    store.saveLevel(levelId, record);
    store.saveCurrentLevel(current);
  }

  void goTo(int levelId) {
    state = Progress(current: levelId, levels: state.levels);
    if (!kAutopilot) ref.read(appStoreProvider).saveCurrentLevel(levelId);
  }
}

final progressProvider =
    NotifierProvider<ProgressNotifier, Progress>(ProgressNotifier.new);
