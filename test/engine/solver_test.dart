import 'package:featherwell_flutter_app/engine/generator/dealer.dart';
import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:featherwell_flutter_app/engine/solver/state_key.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  test('solved boards need no moves', () {
    final result = solve(boardOf(['4:', '4:']));
    expect(result, isA<Solved>());
    expect((result as Solved).moves, isEmpty);
  });

  test('finds the optimal line and it replays to a clear', () {
    final board = boardOf(['4:r b r b', '4:b r b r', '4:', '4:']);
    final result = solve(board) as Solved;
    expect(result.optimal, isTrue);
    var b = board;
    for (final m in result.moves) {
      b = applyMove(b, m).board;
    }
    expect(b.isCleared, isTrue);
  });

  test('detects unsolvable boards', () {
    expect(solve(boardOf(['2:r b', '2:b r'])), isA<Unsolvable>());
  });

  test('reports budget exhaustion as unknown, not unsolvable', () {
    final board = boardOf([
      '4:r b f p', '4:c o r b', '4:f p c o', '4:r b f p',
      '4:c o r b', '4:f p c o', '4:', '4:',
    ]);
    expect(solve(board, nodeBudget: 5), isA<BudgetExceeded>());
  });

  test('canonical key ignores branch order without sleepers only', () {
    final a = boardOf(['4:r b', '4:b', '4:']);
    final b = boardOf(['4:b', '4:r b', '4:']);
    expect(canonicalKey(a), canonicalKey(b));
    final c = boardOf(['4:r B', '4:b', '4:']);
    final d = boardOf(['4:b', '4:r B', '4:']);
    expect(canonicalKey(c), isNot(canonicalKey(d)));
  });

  test('lower bound never exceeds the true minimum on random boards', () {
    final rng = Pcg32(7);
    var checked = 0;
    while (checked < 200) {
      final board = deal(
        const DealSpec(
          species: [Species.robin, Species.bluebird, Species.finch],
          capacities: [4, 4, 4, 4],
          sleepers: 1,
          eggs: 1,
        ),
        rng,
      );
      if (board == null) continue;
      final result = solve(board);
      if (result is Solved) {
        expect(runLowerBound(board), lessThanOrEqualTo(result.moves.length));
      }
      checked++;
    }
  });
}
