import 'package:featherwell_flutter_app/data/levels/showcase_levels.dart';
import 'package:featherwell_flutter_app/engine/generator/difficulty.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final level in showcaseLevels) {
    test('showcase ${level.id} numbers are proven', () {
      final board = level.board;
      expect(board.neighborsFollowRule, isTrue);
      expect(settle(board).events, isEmpty);
      final result = solve(board, nodeBudget: 2000000) as Solved;
      expect(result.optimal, isTrue);
      expect(result.moves.length, level.minMoves);
      expect(scoreDifficulty(board, result.moves).score,
          closeTo(level.difficulty, 0.05));
    });
  }
}
