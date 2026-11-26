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

  test('exactly 15 levels with ids 1..15', () {
    expect([for (final l in onboardingLevels) l.id],
        [for (var i = 1; i <= 15; i++) i]);
  });

  test('level 1 is unchanged', () {
    expect(onboardingLevels.first.branches, ['4:r r r', '4:b b b r', '4:b']);
  });

  test('smooth curve: no jump above 5.0 between consecutive levels', () {
    for (var i = 1; i < onboardingLevels.length; i++) {
      final jump =
          onboardingLevels[i].difficulty - onboardingLevels[i - 1].difficulty;
      expect(jump, lessThanOrEqualTo(5.0),
          reason: 'level ${onboardingLevels[i].id}');
    }
    final last = onboardingLevels.last.difficulty;
    expect(last, inInclusiveRange(22, 28));
  });

  test('one new species per level after the first two, all six by level 8', () {
    final seen = <Species>{};
    for (final level in onboardingLevels) {
      final here = {for (final p in level.board.pieces) p.species};
      expect(here.difference(seen).length,
          lessThanOrEqualTo(level.id == 1 ? 2 : 1),
          reason: 'level ${level.id}');
      seen.addAll(here);
      if (level.id == 8) expect(seen.length, Species.values.length);
    }
  });

  test('no mechanics, capacity 4, at least one spare branch', () {
    for (final level in onboardingLevels) {
      final board = level.board;
      expect(board.branches.every((b) => b.capacity == 4), isTrue);
      expect(board.pieces.every((p) => p is Bird && !p.asleep), isTrue);
      final spare = board.branches.fold(0, (n, b) => n + b.freeSpace);
      expect(spare, greaterThanOrEqualTo(Species.flockSize),
          reason: 'level ${level.id}');
      expect(level.minMoves, lessThanOrEqualTo(22));
    }
  });
}
