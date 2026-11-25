import 'piece.dart';
import 'species.dart';

enum BranchSide { left, right, helper }

/// One branch. [pieces] run from the trunk (index 0) to the tip (last).
final class Branch {
  Branch({
    required this.capacity,
    required this.side,
    required this.row,
    List<Piece> pieces = const [],
  }) : pieces = List.unmodifiable(pieces) {
    if (capacity < 1) throw ArgumentError.value(capacity, 'capacity');
    if (this.pieces.length > capacity) {
      throw ArgumentError('Branch holds ${this.pieces.length} > $capacity');
    }
  }

  final int capacity;
  final BranchSide side;
  final int row;
  final List<Piece> pieces;

  bool get isEmpty => pieces.isEmpty;
  bool get isFull => pieces.length == capacity;
  int get freeSpace => capacity - pieces.length;
  Piece? get tip => pieces.isEmpty ? null : pieces.last;
  bool get isTwig => capacity < Species.flockSize;
  bool get hasSleeper => pieces.any((p) => p is Bird && p.asleep);

  /// A full flock: exactly [Species.flockSize] birds of one species.
  bool get isCompleteFlock {
    if (pieces.length != Species.flockSize) return false;
    final first = pieces.first;
    return pieces.every((p) => p is Bird && p.species == first.species);
  }

  Branch withPieces(List<Piece> next) =>
      Branch(capacity: capacity, side: side, row: row, pieces: next);

  @override
  bool operator ==(Object other) =>
      other is Branch &&
      other.capacity == capacity &&
      other.side == side &&
      other.row == row &&
      _listEquals(other.pieces, pieces);

  @override
  int get hashCode => Object.hash(capacity, side, row, Object.hashAll(pieces));

  @override
  String toString() => '${side.name}$row/$capacity$pieces';
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
