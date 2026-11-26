import '../../engine/model/board.dart';
import '../../engine/model/branch.dart';
import '../../engine/model/level.dart';
import '../../engine/model/move.dart';
import '../../engine/model/species.dart';
import '../../engine/rules/rules.dart';
import '../rules/stars.dart';

sealed class TapResult {
  const TapResult();
}

final class Selected extends TapResult {
  const Selected(this.branch, this.count);
  final int branch;
  final int count;
}

final class Deselected extends TapResult {
  const Deselected(this.branch);
  final int branch;
}

/// A move, summarized for the UI (which may not import engine rules).
final class Moved extends TapResult {
  Moved(this.outcome)
      : from = outcome.events.whereType<BirdsMoved>().first.move.from,
        to = outcome.events.whereType<BirdsMoved>().first.move.to,
        count = outcome.events.whereType<BirdsMoved>().first.count,
        completed = [for (final f in outcome.flocks) f.branch],
        woke = {for (final w in outcome.events.whereType<BirdWoke>()) w.branch}
            .toList(),
        hatched = [
          for (final h in outcome.events.whereType<EggHatched>()) (h.branch, h.slot),
        ];
  final MoveOutcome outcome;
  final List<(int, int)> hatched;
  final int from;
  final int to;
  final int count;
  final List<int> completed;
  final List<int> woke;
}

final class Rejected extends TapResult {
  const Rejected(this.from, this.to);
  final int from;
  final int to;
}

final class Ignored extends TapResult {
  const Ignored();
}

/// One attempt at a level: board, selection, undo history and counters.
final class GameSession {
  GameSession(this.level) : _board = level.board;

  final LevelDef level;
  Board _board;
  int? _selected;
  final List<(Board, int)> _history = [];
  final List<Species> _songOrder = [];
  int _moves = 0;
  int _undos = 0;
  int _hints = 0;
  bool _extraBranchUsed = false;

  Board get board => _board;
  int? get selected => _selected;
  int get moves => _moves;
  int get undos => _undos;
  int get hintsUsed => _hints;
  bool get usedAssist => _hints > 0 || _extraBranchUsed;
  bool get canUndo => _history.isNotEmpty;
  bool get isComplete => _board.isCleared;
  bool get isStuck => isStuckBoard(_board);

  /// Species in the order their flocks completed (the song's arrangement).
  List<Species> get songOrder => List.unmodifiable(_songOrder);

  int get stars => starsFor(
        moves: _moves,
        minMoves: level.minMoves,
        levelId: level.id,
        usedAssist: usedAssist,
      );

  TapResult tap(int branch) {
    if (isComplete || branch < 0 || branch >= _board.length) {
      return const Ignored();
    }
    final current = _selected;
    if (current == null) {
      final run = movableRunLength(_board[branch]);
      if (run == 0) return const Ignored();
      _selected = branch;
      return Selected(branch, run);
    }
    if (current == branch) {
      _selected = null;
      return Deselected(branch);
    }
    final move = Move(current, branch);
    if (!isLegal(_board, move)) return Rejected(current, branch);
    _selected = null;
    return Moved(_apply(move));
  }

  MoveOutcome _apply(Move move) {
    _history.add((_board, _songOrder.length));
    final outcome = applyMove(_board, move);
    _board = outcome.board;
    _moves++;
    for (final f in outcome.flocks) {
      _songOrder.add(f.species);
    }
    return outcome;
  }

  /// Undo is free and unlimited; undone moves never count toward stars.
  bool undo() {
    if (_history.isEmpty) return false;
    final (board, songLength) = _history.removeLast();
    _board = _extraBranchUsed && !_hasHelper(board) ? _withHelper(board) : board;
    _songOrder.removeRange(songLength, _songOrder.length);
    _selected = null;
    _moves--;
    _undos++;
    return true;
  }

  /// Non-empty branches the selected run could land on (for ghost slots).
  Set<int> ghostTargets(int from) => {
        for (var j = 0; j < _board.length; j++)
          if (!_board[j].isEmpty && isLegal(_board, Move(from, j))) j,
      };

  void recordHint() => _hints++;

  int get historyLength => _history.length;
  bool get hasHelperBranch => _hasHelper(_board);

  /// The extra branch: an empty helper twig for the rest of this attempt.
  /// It has no neighbors (wakes nobody) and caps the level at 2 stars.
  void addHelperBranch() {
    if (hasHelperBranch) return;
    _board = _withHelper(_board);
    _extraBranchUsed = true;
    _selected = null;
  }

  /// Whether [board] plus a helper branch would be finishable is for the
  /// caller to check with the solver before offering it.
  static Board withHelperBranch(Board board) => _withHelper(board);

  static bool _hasHelper(Board b) =>
      b.branches.any((x) => x.side == BranchSide.helper);

  static Board _withHelper(Board b) => Board([
        ...b.branches,
        Branch(capacity: 4, side: BranchSide.helper, row: 0),
      ]);

  void markExtraBranchUsed() => _extraBranchUsed = true;

  void cancelSelection() => _selected = null;
}

bool isStuckBoard(Board board) => isStuck(board);
