import '../model/board.dart';
import '../model/move.dart';
import '../model/piece.dart';
import '../rules/rules.dart';
import '../solver/solver.dart';
import '../solver/state_key.dart';

/// Weights for [scoreDifficulty]. Bird count is deliberately the weakest term.
abstract final class DifficultyWeights {
  static const minMoves = 0.5;
  static const decisions = 2.0;
  static const trapRate = 6.0;
  static const tightness = 3.0;
  static const twig = 0.75;
  static const sleeper = 1.5;
  static const egg = 1.0;
  static const bird = 0.05;
}

final class DifficultyReport {
  const DifficultyReport({
    required this.minMoves,
    required this.decisions,
    required this.trapRate,
    required this.tightness,
    required this.twigs,
    required this.sleepers,
    required this.eggs,
    required this.birds,
    required this.score,
  });

  final int minMoves;

  /// States on the optimal line where some legal move costs the player:
  /// a dead end or a longer path.
  final int decisions;

  /// Average share of legal moves along the optimal line that lead to a dead end.
  final double trapRate;

  /// 0 when there is lots of spare space, approaching 1 when there is none.
  final double tightness;
  final int twigs;
  final int sleepers;
  final int eggs;
  final int birds;
  final double score;
}

/// A move a player would seriously consider: the whole run fits on the target.
bool _isPlausible(Board board, Move move) =>
    movableRunLength(board[move.from]) <= board[move.to].freeSpace;

/// A move that visibly makes progress: merges runs or completes a flock.
bool _isProductive(Board before, MoveOutcome outcome) =>
    outcome.flocks.isNotEmpty ||
    runLowerBound(outcome.board) < runLowerBound(before);

/// Scores a solvable board from its proven optimal [solution].
/// A decision is a state where the right move is a park (not productive), or
/// where several productive moves compete and one of them costs the player.
DifficultyReport scoreDifficulty(Board board, List<Move> solution,
    {int nodeBudget = 200000}) {
  var decisions = 0;
  var trapSum = 0.0;
  var current = board;
  // Exact distance per canonical state: >= 0 moves, -1 unsolvable, -2 unknown.
  final distance = <String, int>{};
  var walk = board;
  for (var i = 0; i <= solution.length; i++) {
    distance[canonicalKey(walk)] = solution.length - i;
    if (i < solution.length) walk = applyMove(walk, solution[i]).board;
  }
  int distanceOf(Board b, String key) => distance.putIfAbsent(key, () {
        final r = solve(b, nodeBudget: nodeBudget);
        return switch (r) {
          Solved(:final moves) => moves.length,
          Unsolvable() => -1,
          BudgetExceeded() => -2,
        };
      });
  for (var i = 0; i < solution.length; i++) {
    final remaining = solution.length - i;
    final seen = <String>{canonicalKey(current)};
    var options = 0;
    var productive = 0;
    var traps = 0;
    var costlyProductive = false;
    for (final move in legalMoves(current)) {
      if (!_isPlausible(current, move)) continue;
      final outcome = applyMove(current, move);
      final next = outcome.board;
      final key = canonicalKey(next);
      if (!seen.add(key)) continue;
      options++;
      final isProductive = _isProductive(current, outcome);
      if (isProductive) productive++;
      final d = distanceOf(next, key);
      if (d >= 0 && d <= remaining - 1) continue;
      if (isProductive) costlyProductive = true;
      if (d == -1) traps++;
    }
    final optimalIsPark =
        !_isProductive(current, applyMove(current, solution[i]));
    if ((optimalIsPark && options > 1) ||
        (productive > 1 && costlyProductive)) {
      decisions++;
    }
    if (options > 0) trapSum += traps / options;
    current = applyMove(current, solution[i]).board;
  }

  final birds = board.pieces.length;
  final capacity = board.branches.fold(0, (n, b) => n + b.capacity);
  final spare = capacity - birds;
  final tightness = 1 / (1 + spare / 4);
  final twigs = board.branches.where((b) => b.isTwig).length;
  final sleepers = board.pieces.where((p) => p is Bird && p.asleep).length;
  final eggs = board.pieces.whereType<Egg>().length;
  final trapRate = solution.isEmpty ? 0.0 : trapSum / solution.length;

  final score = DifficultyWeights.minMoves * solution.length +
      DifficultyWeights.decisions * decisions +
      DifficultyWeights.trapRate * trapRate +
      DifficultyWeights.tightness * tightness +
      DifficultyWeights.twig * twigs +
      DifficultyWeights.sleeper * sleepers +
      DifficultyWeights.egg * eggs +
      DifficultyWeights.bird * birds;

  return DifficultyReport(
    minMoves: solution.length,
    decisions: decisions,
    trapRate: trapRate,
    tightness: tightness,
    twigs: twigs,
    sleepers: sleepers,
    eggs: eggs,
    birds: birds,
    score: score,
  );
}
