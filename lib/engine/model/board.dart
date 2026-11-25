import 'branch.dart';
import 'piece.dart';

/// An immutable board. [neighbors] lists, per branch index, the branches whose
/// completed flocks wake its sleepers.
final class Board {
  Board(List<Branch> branches, {List<List<int>>? neighbors})
      : branches = List.unmodifiable(branches),
        neighbors = List.unmodifiable(
          (neighbors ?? deriveNeighbors(branches)).map(List<int>.unmodifiable),
        ) {
    if (this.neighbors.length != this.branches.length) {
      throw ArgumentError('neighbors must have one entry per branch');
    }
  }

  final List<Branch> branches;
  final List<List<int>> neighbors;

  int get length => branches.length;
  Branch operator [](int i) => branches[i];

  bool get isCleared => branches.every((b) => b.isEmpty);
  bool get hasSleepers => branches.any((b) => b.hasSleeper);

  int get pieceCount => branches.fold(0, (n, b) => n + b.pieces.length);

  Iterable<Piece> get pieces => branches.expand((b) => b.pieces);

  Board withBranches(List<Branch> next) => Board(next, neighbors: neighbors);

  /// The fixed neighbor rule: same side, directly above or below. Helpers have none.
  static List<List<int>> deriveNeighbors(List<Branch> branches) => [
        for (final b in branches)
          [
            for (var j = 0; j < branches.length; j++)
              if (b.side != BranchSide.helper &&
                  branches[j].side == b.side &&
                  (branches[j].row - b.row).abs() == 1)
                j,
          ],
      ];

  bool get neighborsFollowRule {
    final derived = deriveNeighbors(branches);
    for (var i = 0; i < derived.length; i++) {
      final a = [...derived[i]]..sort();
      final b = [...neighbors[i]]..sort();
      if (a.length != b.length) return false;
      for (var k = 0; k < a.length; k++) {
        if (a[k] != b[k]) return false;
      }
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    if (other is! Board || other.length != length) return false;
    for (var i = 0; i < length; i++) {
      if (other.branches[i] != branches[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(branches);

  @override
  String toString() => branches.join('\n');
}
