import 'package:featherwell_flutter_app/engine/generator/dealer.dart';
import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:flutter_test/flutter_test.dart';

import 'oracle.dart';

const _specs = <DealSpec>[
  DealSpec(species: [Species.robin, Species.bluebird], capacities: [4, 4, 4]),
  DealSpec(
      species: [Species.robin, Species.bluebird], capacities: [4, 4, 2, 3]),
  DealSpec(
      species: [Species.robin, Species.bluebird, Species.finch],
      capacities: [4, 4, 4, 4]),
  DealSpec(
      species: [Species.robin, Species.bluebird, Species.finch],
      capacities: [4, 4, 4, 2, 2]),
  DealSpec(
      species: [Species.robin, Species.bluebird],
      capacities: [4, 4, 4, 4],
      sleepers: 2),
  DealSpec(
      species: [Species.robin, Species.bluebird, Species.finch],
      capacities: [4, 4, 4, 4, 3],
      sleepers: 2),
  DealSpec(
      species: [Species.robin, Species.bluebird],
      capacities: [4, 4, 4],
      eggs: 2),
  DealSpec(
      species: [Species.robin, Species.bluebird, Species.finch],
      capacities: [4, 4, 4, 4],
      sleepers: 1,
      eggs: 2),
  DealSpec(
      species: [Species.robin, Species.bluebird],
      capacities: [4, 4, 4, 4],
      flocksPerSpecies: 2),
];

void main() {
  test('solver agrees with the brute-force oracle on a large batch', () {
    final rng = Pcg32(20261125);
    const perSpec = int.fromEnvironment('ORACLE_BATCH', defaultValue: 150);
    var compared = 0;
    var unsolvable = 0;
    var maxMoves = 0;
    for (final spec in _specs) {
      var done = 0;
      while (done < perSpec) {
        final board = deal(spec, rng);
        if (board == null) continue;
        final oracle = oracleMinMoves(board);
        if (oracle == null) continue;
        final result = solve(board, nodeBudget: 1000000);
        switch (result) {
          case Solved(:final moves, :final optimal):
            expect(optimal, isTrue);
            expect(moves.length, oracle, reason: 'min moves differ:\n$board');
            if (moves.length > maxMoves) maxMoves = moves.length;
          case Unsolvable():
            expect(oracle, -1, reason: 'solver says unsolvable:\n$board');
            unsolvable++;
          case BudgetExceeded():
            fail('budget hit on a small board:\n$board');
        }
        done++;
        compared++;
      }
    }
    // ignore: avoid_print
    print('compared $compared, unsolvable $unsolvable, max min-moves $maxMoves');
    expect(compared, perSpec * _specs.length);
    expect(unsolvable, greaterThan(0), reason: 'batch must include dead deals');
    expect(maxMoves, greaterThan(5), reason: 'batch must include real puzzles');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
