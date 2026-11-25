import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:featherwell_flutter_app/state/game/game_session.dart';
import 'package:featherwell_flutter_app/state/rules/stars.dart';
import 'package:flutter_test/flutter_test.dart';

GameSession _session(List<String> branches, {int id = 20, int min = 2}) =>
    GameSession(LevelDef(
      id: id,
      biome: Biome.meadow,
      board: parseBoard(branches),
      minMoves: min,
      difficulty: 0,
    ));

void main() {
  group('taps', () {
    test('select, cancel, move, reject', () {
      final s = _session(['4:r r r', '4:b b b r', '4:b']);
      expect(s.tap(1), isA<Selected>());
      expect(s.tap(1), isA<Deselected>());
      expect(s.selected, isNull);
      s.tap(2);
      final rejected = s.tap(0);
      expect(rejected, isA<Rejected>());
      expect(s.selected, 2, reason: 'the bird stays selected after a reject');
      s.tap(2);
      s.tap(1);
      final moved = s.tap(0);
      expect(moved, isA<Moved>());
      expect((moved as Moved).outcome.flocks.single.species, Species.robin);
      expect(s.moves, 1);
    });

    test('tapping an empty or blocked branch does nothing', () {
      final s = _session(['4:b R', '4:']);
      expect(s.tap(1), isA<Ignored>());
      expect(s.tap(0), isA<Ignored>());
    });
  });

  group('undo', () {
    test('restores the board, the song and the move count', () {
      final s = _session(['4:r r r', '4:b b b r', '4:b']);
      s.tap(1);
      s.tap(0);
      expect(s.songOrder, [Species.robin]);
      expect(s.undo(), isTrue);
      expect(s.songOrder, isEmpty);
      expect(s.moves, 0);
      expect(s.undos, 1);
      expect(s.board[0].pieces.length, 3);
      expect(s.undo(), isFalse);
    });

    test('undone moves never count toward stars', () {
      final s = _session(['4:r r r', '4:b b b r', '4:b']);
      for (var i = 0; i < 5; i++) {
        s.tap(1);
        s.tap(0);
        s.undo();
      }
      s.tap(1);
      s.tap(0);
      s.tap(2);
      s.tap(1);
      expect(s.isComplete, isTrue);
      expect(s.moves, 2);
      expect(s.stars, 3);
    });
  });

  group('stars', () {
    test('thresholds after onboarding', () {
      expect(threeStarMoves(minMoves: 10, levelId: 20), 12);
      expect(threeStarMoves(minMoves: 20, levelId: 20), 24);
      expect(starsFor(moves: 12, minMoves: 10, levelId: 20, usedAssist: false),
          3);
      expect(starsFor(moves: 13, minMoves: 10, levelId: 20, usedAssist: false),
          2);
      expect(starsFor(moves: 16, minMoves: 10, levelId: 20, usedAssist: false),
          2);
      expect(starsFor(moves: 17, minMoves: 10, levelId: 20, usedAssist: false),
          1);
    });

    test('onboarding uses min + 50% for three stars', () {
      expect(threeStarMoves(minMoves: 10, levelId: 3), 15);
      expect(starsFor(moves: 15, minMoves: 10, levelId: 15, usedAssist: false),
          3);
    });

    test('any assist caps at two stars', () {
      expect(starsFor(moves: 10, minMoves: 10, levelId: 20, usedAssist: true),
          2);
      final s = _session(['4:r r r', '4:b b b r', '4:b']);
      s.recordHint();
      s.tap(1);
      s.tap(0);
      s.tap(2);
      s.tap(1);
      expect(s.stars, 2);
    });
  });
}
