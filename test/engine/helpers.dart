import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/branch.dart';
import 'package:featherwell_flutter_app/engine/model/piece.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';

const _letters = {
  'r': Species.robin,
  'b': Species.bluebird,
  'f': Species.finch,
  'p': Species.parakeet,
  'c': Species.cardinal,
  'o': Species.owl,
};

/// Parses "4:r r b" (capacity 4, trunk→tip). Uppercase = asleep, `e` prefix = egg.
Branch branchOf(String spec, {required BranchSide side, required int row}) {
  final colon = spec.indexOf(':');
  final capacity = int.parse(spec.substring(0, colon));
  final tokens = spec.substring(colon + 1).trim();
  final pieces = <Piece>[
    for (final t in tokens.isEmpty ? <String>[] : tokens.split(RegExp(r'\s+')))
      if (t.startsWith('e'))
        Egg(_letters[t.substring(1)]!)
      else if (t == t.toUpperCase())
        Bird(_letters[t.toLowerCase()]!, asleep: true)
      else
        Bird(_letters[t]!),
  ];
  return Branch(capacity: capacity, side: side, row: row, pieces: pieces);
}

/// Zigzag board from branch specs (even index left, odd right).
Board boardOf(List<String> specs) => Board([
      for (var i = 0; i < specs.length; i++)
        branchOf(specs[i],
            side: i.isEven ? BranchSide.left : BranchSide.right, row: i ~/ 2),
    ]);
