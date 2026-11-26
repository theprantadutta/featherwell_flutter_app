import '../model/board.dart';
import '../model/move.dart';
import '../model/piece.dart';
import '../model/species.dart';
import '../rules/rules.dart';
import 'min_heap.dart';
import 'state_key.dart';

sealed class SolveResult {
  const SolveResult(this.nodes);
  final int nodes;
}

final class Solved extends SolveResult {
  const Solved(this.moves, {required this.optimal, required int nodes})
      : super(nodes);
  final List<Move> moves;
  final bool optimal;
}

final class Unsolvable extends SolveResult {
  const Unsolvable({required int nodes}) : super(nodes);
}

final class BudgetExceeded extends SolveResult {
  const BudgetExceeded({required int nodes}) : super(nodes);
}

/// Lower bound on moves left: a move merges at most one run into another, and
/// a species must reach one run per flock it still forms (eggs included).
/// Clearing a flock removes a run and a flock together, so the bound is consistent.
int runLowerBound(Board board) {
  final n = Species.values.length;
  final runs = List<int>.filled(n, 0);
  final count = List<int>.filled(n, 0);
  for (final branch in board.branches) {
    Species? previous;
    for (final p in branch.pieces) {
      count[p.species.index]++;
      if (p is! Bird) {
        previous = null;
        continue;
      }
      if (p.species != previous) runs[p.species.index]++;
      previous = p.species;
    }
  }
  var h = 0;
  for (var s = 0; s < n; s++) {
    final flocks = (count[s] + Species.flockSize - 1) ~/ Species.flockSize;
    if (runs[s] > flocks) h += runs[s] - flocks;
  }
  return h;
}

final class _Node {
  _Node(this.board, this.g, this.h, this.parent, this.move, this.order);

  /// Dropped once expanded: the path is rebuilt from moves, so only the
  /// frontier keeps boards alive (much less memory, same search order).
  Board? board;
  final int g;
  final int h;
  final _Node? parent;
  final Move? move;
  final int order;
  int get f => g + h;
}

/// A* search with canonical-state deduplication and a node budget.
/// [weight] > 1 trades optimality for speed (hints); 1 proves the minimum.
SolveResult solve(Board start, {int nodeBudget = 200000, double weight = 1}) {
  if (start.isCleared) return const Solved([], optimal: true, nodes: 0);
  final open = MinHeap<_Node>((a, b) {
    final fa = a.g + weight * a.h;
    final fb = b.g + weight * b.h;
    if (fa != fb) return fa < fb ? -1 : 1;
    if (a.h != b.h) return a.h - b.h;
    return a.order - b.order;
  });
  final bestG = <String, int>{};
  var order = 0;
  open.add(_Node(start, 0, runLowerBound(start), null, null, order++));
  bestG[canonicalKey(start)] = 0;
  var expanded = 0;
  while (!open.isEmpty) {
    final node = open.removeFirst();
    final board = node.board!;
    node.board = null;
    if (board.isCleared) {
      final moves = <Move>[];
      var n = node;
      while (n.parent != null) {
        moves.add(n.move!);
        n = n.parent!;
      }
      return Solved(moves.reversed.toList(),
          optimal: weight == 1, nodes: expanded);
    }
    if ((bestG[canonicalKey(board)] ?? 1 << 30) < node.g) continue;
    if (++expanded > nodeBudget) return BudgetExceeded(nodes: expanded);
    for (final move in legalMoves(board)) {
      if (_isPointless(board, move)) continue;
      final next = applyMove(board, move).board;
      final key = canonicalKey(next);
      final g = node.g + 1;
      if ((bestG[key] ?? 1 << 30) <= g) continue;
      bestG[key] = g;
      open.add(_Node(next, g, runLowerBound(next), node, move, order++));
    }
  }
  return Unsolvable(nodes: expanded);
}

/// Whether [start] can be cleared in at most [limit] moves: true, false, or
/// null if [nodeBudget] ran out. Depth-bounded A*, cheap when the bound is tight.
bool? solvableWithin(Board start, int limit, {int nodeBudget = 200000}) {
  if (start.isCleared) return true;
  if (runLowerBound(start) > limit) return false;
  final open = MinHeap<_Node>((a, b) {
    if (a.f != b.f) return a.f - b.f;
    return a.order - b.order;
  });
  final bestG = <String, int>{canonicalKey(start): 0};
  var order = 0;
  open.add(_Node(start, 0, runLowerBound(start), null, null, order++));
  var expanded = 0;
  while (!open.isEmpty) {
    final node = open.removeFirst();
    final board = node.board!;
    if (board.isCleared) return true;
    if ((bestG[canonicalKey(board)] ?? 1 << 30) < node.g) continue;
    if (++expanded > nodeBudget) return null;
    for (final move in legalMoves(board)) {
      if (_isPointless(board, move)) continue;
      final next = applyMove(board, move).board;
      final g = node.g + 1;
      final h = runLowerBound(next);
      if (g + h > limit) continue;
      final key = canonicalKey(next);
      if ((bestG[key] ?? 1 << 30) <= g) continue;
      bestG[key] = g;
      open.add(_Node(next, g, h, null, move, order++));
    }
  }
  return false;
}

/// Moving a branch's only run onto an empty branch of the same capacity changes
/// nothing unless positions matter (sleepers on the board).
bool _isPointless(Board board, Move move) {
  final source = board[move.from];
  final target = board[move.to];
  if (!target.isEmpty || board.hasSleepers) return false;
  if (target.capacity != source.capacity) return false;
  return movableRunLength(source) == source.pieces.length &&
      source.pieces.every((p) => p is Bird);
}
