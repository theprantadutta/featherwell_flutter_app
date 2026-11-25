import 'model/board.dart';
import 'model/branch.dart';
import 'model/piece.dart';
import 'model/species.dart';

const _letters = {
  'r': Species.robin,
  'b': Species.bluebird,
  'f': Species.finch,
  'p': Species.parakeet,
  'c': Species.cardinal,
  'o': Species.owl,
};

/// Parses "4:r r b" (capacity, then pieces trunk→tip). Uppercase = asleep,
/// `e` prefix = egg.
Branch parseBranch(String spec, {required BranchSide side, required int row}) {
  final colon = spec.indexOf(':');
  if (colon < 1) throw FormatException('Missing capacity', spec);
  final capacity = int.parse(spec.substring(0, colon));
  final body = spec.substring(colon + 1).trim();
  final pieces = <Piece>[
    for (final t in body.isEmpty ? const <String>[] : body.split(RegExp(r'\s+')))
      _parsePiece(t, spec),
  ];
  return Branch(capacity: capacity, side: side, row: row, pieces: pieces);
}

Piece _parsePiece(String t, String spec) {
  if (t.length == 2 && t[0] == 'e') {
    final s = _letters[t[1]];
    if (s != null) return Egg(s);
  }
  if (t.length == 1) {
    final s = _letters[t.toLowerCase()];
    if (s != null) return Bird(s, asleep: t != t.toLowerCase());
  }
  throw FormatException('Unknown piece "$t"', spec);
}

/// Zigzag board from branch specs: even indexes left, odd right.
Board parseBoard(List<String> specs) => Board([
      for (var i = 0; i < specs.length; i++)
        parseBranch(specs[i],
            side: i.isEven ? BranchSide.left : BranchSide.right, row: i ~/ 2),
    ]);

String formatBranch(Branch b) {
  final letters = {for (final e in _letters.entries) e.value: e.key};
  final tokens = [
    for (final p in b.pieces)
      switch (p) {
        Egg() => 'e${letters[p.species]}',
        Bird(asleep: true) => letters[p.species]!.toUpperCase(),
        Bird() => letters[p.species]!,
      },
  ];
  return '${b.capacity}:${tokens.join(' ')}';
}
