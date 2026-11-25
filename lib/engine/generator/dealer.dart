import '../model/board.dart';
import '../model/branch.dart';
import '../model/piece.dart';
import '../model/species.dart';
import '../rules/rules.dart';
import 'pcg32.dart';

/// What to deal. [capacities] lists every branch top to bottom in zigzag order.
final class DealSpec {
  const DealSpec({
    required this.species,
    required this.capacities,
    this.sleepers = 0,
    this.eggs = 0,
    this.flocksPerSpecies = 1,
  });

  final List<Species> species;
  final List<int> capacities;
  final int sleepers;
  final int eggs;
  final int flocksPerSpecies;

  int get pieceCount => species.length * flocksPerSpecies * Species.flockSize;
  int get totalCapacity => capacities.fold(0, (a, b) => a + b);
}

/// Zigzag tree layout: even indexes on the left, odd on the right.
List<Branch> zigzagBranches(List<int> capacities) => [
      for (var i = 0; i < capacities.length; i++)
        Branch(
          capacity: capacities[i],
          side: i.isEven ? BranchSide.left : BranchSide.right,
          row: i ~/ 2,
        ),
    ];

/// Deals one random board, or null if this attempt broke a placement rule.
/// Rules: no egg at a tip, no flock already complete, settling changes nothing.
Board? deal(DealSpec spec, Pcg32 rng) {
  if (spec.pieceCount > spec.totalCapacity) {
    throw ArgumentError('More pieces than space');
  }
  final pieces = <Piece>[
    for (final s in spec.species)
      for (var i = 0; i < spec.flocksPerSpecies * Species.flockSize; i++)
        Bird(s),
  ];
  rng.shuffle(pieces);
  for (var i = 0; i < spec.eggs; i++) {
    pieces[i] = Egg(pieces[i].species);
  }
  for (var i = spec.eggs; i < spec.eggs + spec.sleepers; i++) {
    pieces[i] = Bird(pieces[i].species, asleep: true);
  }
  rng.shuffle(pieces);

  final slots = <int>[
    for (var b = 0; b < spec.capacities.length; b++)
      for (var s = 0; s < spec.capacities[b]; s++) b,
  ];
  rng.shuffle(slots);
  final fill = List<List<Piece>>.generate(spec.capacities.length, (_) => []);
  for (var i = 0; i < pieces.length; i++) {
    fill[slots[i]].add(pieces[i]);
  }

  final layout = zigzagBranches(spec.capacities);
  final board = Board([
    for (var b = 0; b < layout.length; b++) layout[b].withPieces(fill[b]),
  ]);
  if (board.branches.any((b) => b.tip is Egg || b.isCompleteFlock)) return null;
  if (settle(board).events.isNotEmpty) return null;
  return board;
}
