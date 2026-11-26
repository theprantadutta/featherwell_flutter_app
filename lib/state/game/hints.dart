import 'dart:isolate';

import '../../engine/model/board.dart';
import '../../engine/model/move.dart';
import '../../engine/solver/solver.dart';

/// A hint either resolved to a move or could not be found. Rewards for a
/// rewarded ad may only be granted for [HintResolved].
sealed class HintOutcome {
  const HintOutcome();
}

final class HintResolved extends HintOutcome {
  const HintResolved(this.move);
  final Move move;
}

final class HintUnavailable extends HintOutcome {
  const HintUnavailable();
}

/// Finds the next move on a background isolate; the UI never blocks.
Future<HintOutcome> findHint(Board board) async {
  final result = await Isolate.run(() => solve(board, nodeBudget: 400000));
  return switch (result) {
    Solved(:final moves) when moves.isNotEmpty => HintResolved(moves.first),
    _ => const HintUnavailable(),
  };
}

/// Whether [board] can still be finished: true, false, or null when the search
/// budget ran out (treat as unknown, never as stuck).
Future<bool?> checkSolvable(Board board) async {
  final result = await Isolate.run(() => solve(board, nodeBudget: 300000, weight: 1.5));
  return switch (result) {
    Solved() => true,
    Unsolvable() => false,
    BudgetExceeded() => null,
  };
}
