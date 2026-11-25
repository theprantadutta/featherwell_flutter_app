import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/state_key.dart';

/// Brute-force oracle: breadth-first over exact states, no canonicalization,
/// no heuristic, no pruning. Returns the minimum moves, -1 if unsolvable, or
/// null if [maxStates] was hit.
int? oracleMinMoves(Board start, {int maxStates = 400000}) {
  if (start.isCleared) return 0;
  final seen = <String>{exactKey(start)};
  var frontier = <Board>[start];
  var depth = 0;
  while (frontier.isNotEmpty) {
    depth++;
    final next = <Board>[];
    for (final board in frontier) {
      for (final move in legalMoves(board)) {
        final after = applyMove(board, move).board;
        if (after.isCleared) return depth;
        if (seen.add(exactKey(after))) {
          if (seen.length > maxStates) return null;
          next.add(after);
        }
      }
    }
    frontier = next;
  }
  return -1;
}
