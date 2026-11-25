import '../model/board.dart';
import '../model/branch.dart';
import '../model/move.dart';
import '../model/piece.dart';
import '../model/species.dart';

/// Something that happened while applying a move, in order, for animation.
sealed class MoveEvent {
  const MoveEvent();
}

final class BirdsMoved extends MoveEvent {
  const BirdsMoved(this.move, this.species, this.count);
  final Move move;
  final Species species;
  final int count;
}

final class EggHatched extends MoveEvent {
  const EggHatched(this.branch, this.slot, this.species);
  final int branch;
  final int slot;
  final Species species;
}

final class FlockCompleted extends MoveEvent {
  const FlockCompleted(this.branch, this.species);
  final int branch;
  final Species species;
}

final class BirdWoke extends MoveEvent {
  const BirdWoke(this.branch, this.slot, this.byBranch);
  final int branch;
  final int slot;
  final int byBranch;
}

final class MoveOutcome {
  const MoveOutcome(this.board, this.events);
  final Board board;
  final List<MoveEvent> events;

  Iterable<FlockCompleted> get flocks => events.whereType<FlockCompleted>();
}

/// The movable run at the tip of [branch]: awake birds of the tip's species.
int movableRunLength(Branch branch) {
  final tip = branch.tip;
  if (tip is! Bird || tip.asleep) return 0;
  var n = 0;
  for (var i = branch.pieces.length - 1; i >= 0; i--) {
    final p = branch.pieces[i];
    if (p is Bird && !p.asleep && p.species == tip.species) {
      n++;
    } else {
      break;
    }
  }
  return n;
}

/// Whether [target] accepts birds of [species]: empty, or a matching bird at
/// its tip (awake or asleep) with free space.
bool accepts(Branch target, Species species) {
  if (target.isFull) return false;
  final tip = target.tip;
  return tip == null || (tip is Bird && tip.species == species);
}

bool isLegal(Board board, Move move) {
  if (move.from == move.to) return false;
  if (move.from < 0 || move.to < 0) return false;
  if (move.from >= board.length || move.to >= board.length) return false;
  final source = board[move.from];
  if (movableRunLength(source) == 0) return false;
  return accepts(board[move.to], source.tip!.species);
}

List<Move> legalMoves(Board board) {
  final moves = <Move>[];
  for (var from = 0; from < board.length; from++) {
    final source = board[from];
    if (movableRunLength(source) == 0) continue;
    final species = source.tip!.species;
    for (var to = 0; to < board.length; to++) {
      if (to != from && accepts(board[to], species)) moves.add(Move(from, to));
    }
  }
  return moves;
}

bool isStuck(Board board) => !board.isCleared && legalMoves(board).isEmpty;

/// Applies a legal [move], then resolves hatching, completion and waking
/// until the board is stable.
MoveOutcome applyMove(Board board, Move move) {
  if (!isLegal(board, move)) throw ArgumentError('Illegal move $move');
  final branches = [for (final b in board.branches) [...b.pieces]];
  final source = branches[move.from];
  final target = branches[move.to];
  final species = source.last.species;
  final run = movableRunLength(board[move.from]);
  final count = run < board[move.to].freeSpace ? run : board[move.to].freeSpace;
  for (var i = 0; i < count; i++) {
    target.add(source.removeLast());
  }
  final events = <MoveEvent>[BirdsMoved(move, species, count)];
  _resolve(board, branches, events);
  return MoveOutcome(_rebuild(board, branches), events);
}

/// Resolves a freshly dealt board (exposed eggs, ready flocks). Generators
/// reject levels where this changes anything.
MoveOutcome settle(Board board) {
  final branches = [for (final b in board.branches) [...b.pieces]];
  final events = <MoveEvent>[];
  _resolve(board, branches, events);
  return MoveOutcome(_rebuild(board, branches), events);
}

void _resolve(Board board, List<List<Piece>> branches, List<MoveEvent> events) {
  var changed = true;
  while (changed) {
    changed = false;
    for (var b = 0; b < branches.length; b++) {
      final pieces = branches[b];
      if (pieces.isNotEmpty && pieces.last is Egg) {
        final egg = pieces.removeLast();
        pieces.add(Bird(egg.species));
        events.add(EggHatched(b, pieces.length - 1, egg.species));
        changed = true;
      }
    }
    for (var b = 0; b < branches.length; b++) {
      final pieces = branches[b];
      if (!_isCompleteFlock(pieces)) continue;
      final species = pieces.first.species;
      pieces.clear();
      events.add(FlockCompleted(b, species));
      changed = true;
      for (final n in board.neighbors[b]) {
        final neighbor = branches[n];
        for (var s = 0; s < neighbor.length; s++) {
          final p = neighbor[s];
          if (p is Bird && p.asleep) {
            neighbor[s] = p.awake();
            events.add(BirdWoke(n, s, b));
          }
        }
      }
    }
  }
}

bool _isCompleteFlock(List<Piece> pieces) {
  if (pieces.length != Species.flockSize) return false;
  final first = pieces.first;
  return pieces.every((p) => p is Bird && p.species == first.species);
}

Board _rebuild(Board board, List<List<Piece>> branches) => board.withBranches([
      for (var i = 0; i < branches.length; i++)
        board[i].withPieces(branches[i]),
    ]);
