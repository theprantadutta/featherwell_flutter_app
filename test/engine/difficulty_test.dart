import 'package:featherwell_flutter_app/engine/generator/dealer.dart';
import 'package:featherwell_flutter_app/engine/generator/difficulty.dart';
import 'package:featherwell_flutter_app/engine/generator/pcg32.dart';
import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';
import 'oracle.dart';

DifficultyReport _score(Board board) {
  final solved = solve(board) as Solved;
  return scoreDifficulty(board, solved.moves);
}

void main() {
  test('solvableWithin matches the oracle bound exactly', () {
    final rng = Pcg32(31);
    var checked = 0;
    while (checked < 150) {
      final board = deal(
        const DealSpec(
          species: [Species.robin, Species.bluebird, Species.finch],
          capacities: [4, 4, 4, 4],
          sleepers: 1,
        ),
        rng,
      );
      if (board == null) continue;
      final min = oracleMinMoves(board);
      if (min == null) continue;
      if (min < 0) {
        expect(solvableWithin(board, 40), isFalse);
      } else {
        expect(solvableWithin(board, min), isTrue);
        if (min > 0) expect(solvableWithin(board, min - 1), isFalse);
      }
      checked++;
    }
  });

  test('a large board that plays itself scores below a small board of real '
      'decisions', () {
    final selfPlaying = boardOf([
      '4:r r r', '4:b b b', '4:f f f', '4:p p p',
      '4:c c c', '4:o o o', '4:r b f', '4:p c o',
    ]);
    final big = _score(selfPlaying);
    expect(big.decisions, 0);
    expect(big.birds, 24);

    final rng = Pcg32(5);
    DifficultyReport? best;
    var tried = 0;
    while (tried < 60) {
      final board = deal(
        const DealSpec(
          species: [Species.robin, Species.bluebird, Species.finch],
          capacities: [4, 4, 4, 4],
        ),
        rng,
      );
      if (board == null || solve(board) is! Solved) continue;
      final r = _score(board);
      if (best == null || r.decisions > best.decisions) best = r;
      tried++;
    }
    expect(best!.birds, 12);
    expect(best.decisions, greaterThanOrEqualTo(3));
    expect(big.score, lessThan(best.score));
  });

  test('mechanics raise the score of an otherwise identical board', () {
    final plain = _score(boardOf(['4:r b r b', '4:b r b r', '4:', '4:']));
    final sleepy = _score(boardOf(['4:R b r b', '4:b r b r', '4:', '4:']));
    expect(sleepy.sleepers, 1);
    expect(sleepy.score, greaterThan(plain.score));
  });
}
