import '../model/board.dart';
import '../model/branch.dart';
import '../model/piece.dart';

/// A string key per board. Branch order is ignored only while no sleepers
/// remain: sleepers wake by neighbor position, so position matters until then.
String canonicalKey(Board board) {
  final parts = [for (final b in board.branches) branchKey(b)];
  if (!board.hasSleepers) parts.sort();
  return parts.join('|');
}

/// An exact key that always keeps branch order (used by the oracle).
String exactKey(Board board) => board.branches.map(branchKey).join('|');

String branchKey(Branch b) {
  final codes = <int>[65 + b.capacity];
  for (final p in b.pieces) {
    codes.add(switch (p) {
      Bird(asleep: false) => 97 + p.species.index,
      Bird(asleep: true) => 110 + p.species.index,
      Egg() => 48 + p.species.index,
    });
  }
  return String.fromCharCodes(codes);
}
