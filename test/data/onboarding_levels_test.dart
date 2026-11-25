import 'package:featherwell_flutter_app/data/levels/onboarding_levels.dart';
import 'package:featherwell_flutter_app/engine/generator/difficulty.dart';
import 'package:featherwell_flutter_app/engine/model/piece.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:featherwell_flutter_app/engine/solver/solver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final level in onboardingLevels) {
    test('level ${level.id} is valid and its numbers are proven', () {
      final board = level.board;
      expect(board.length, lessThanOrEqualTo(8));
      expect(board.neighborsFollowRule, isTrue);
      expect(settle(board).events, isEmpty, reason: 'no egg at a tip, no flock');
      final counts = <Species, int>{};
      for (final p in board.pieces) {
        counts[p.species] = (counts[p.species] ?? 0) + 1;
      }
      expect(counts.values.every((c) => c == Species.flockSize), isTrue,
          reason: 'one flock per species');
      final result = solve(board, nodeBudget: 3000000);
      expect(result, isA<Solved>());
      final moves = (result as Solved).moves;
      expect(result.optimal, isTrue);
      expect(moves.length, level.minMoves);
      final report = scoreDifficulty(board, moves);
      expect(report.score, closeTo(level.difficulty, 0.05));
      expect(report.trapRate, 0, reason: 'onboarding has no dead ends');
      expect(board.pieces.whereType<Egg>(), isEmpty);
    });
  }

  test('level 1 completes its first flock on the first move', () {
    final board = onboardingLevels.first.board;
    final first = (solve(board) as Solved).moves.first;
    expect(applyMove(board, first).flocks, isNotEmpty);
  });
}
