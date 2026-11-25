import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/branch.dart';
import 'package:featherwell_flutter_app/engine/model/move.dart';
import 'package:featherwell_flutter_app/engine/model/piece.dart';
import 'package:featherwell_flutter_app/engine/model/species.dart';
import 'package:featherwell_flutter_app/engine/rules/rules.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  group('moves', () {
    test('moves the whole matching run onto an empty branch', () {
      final board = boardOf(['4:b r r', '4:']);
      final out = applyMove(board, const Move(0, 1));
      expect(out.board[0].pieces, [const Bird(Species.bluebird)]);
      expect(out.board[1].pieces.length, 2);
      expect((out.events.first as BirdsMoved).count, 2);
    });

    test('run is truncated to the free space', () {
      final board = boardOf(['4:r r r', '4:b b r']);
      final out = applyMove(board, const Move(0, 1));
      expect(out.board[0].pieces.length, 2);
      expect(out.board[1].isFull, isTrue);
    });

    test('target tip must match', () {
      final board = boardOf(['4:r', '4:b']);
      expect(isLegal(board, const Move(0, 1)), isFalse);
      expect(() => applyMove(board, const Move(0, 1)), throwsArgumentError);
    });

    test('full target and same branch are illegal', () {
      final board = boardOf(['4:r', '4:r r r r', '4:']);
      expect(isLegal(board, const Move(0, 0)), isFalse);
      expect(legalMoves(board).where((m) => m.to == 1), isEmpty);
    });

    test('thin twig capacity', () {
      final board = boardOf(['4:r r r', '2:']);
      final out = applyMove(board, const Move(0, 1));
      expect(out.board[1].pieces.length, 2);
      expect(out.board[1].isTwig, isTrue);
    });

    test('stuck when no legal move remains', () {
      final board = boardOf(['2:r b', '2:b r']);
      expect(isStuck(board), isTrue);
    });
  });

  group('flocks', () {
    test('four of a kind complete and clear', () {
      final board = boardOf(['4:b r r', '4:r']);
      final out = applyMove(board, const Move(1, 0));
      expect(out.board.isCleared, isFalse);
      final board2 = boardOf(['4:r r r', '4:r']);
      final out2 = applyMove(board2, const Move(1, 0));
      expect(out2.board.isCleared, isTrue);
      expect(out2.flocks.single.species, Species.robin);
    });

    test('twigs never complete', () {
      final board = boardOf(['3:r r', '4:r']);
      final out = applyMove(board, const Move(1, 0));
      expect(out.flocks, isEmpty);
    });
  });

  group('sleepy birds', () {
    test('a sleeper cannot move and blocks birds beneath it', () {
      final board = boardOf(['4:b R', '4:']);
      expect(legalMoves(board), isEmpty);
    });

    test('birds can land on a sleeper of the same species', () {
      final board = boardOf(['4:R', '4:r']);
      expect(isLegal(board, const Move(1, 0)), isTrue);
    });

    test('a flock wakes sleepers directly above or below on the same side', () {
      // 0:left row0, 1:right row0, 2:left row1, 3:right row1, 4:left row2
      final board = boardOf(['4:B', '4:F', '4:r r r', '4:O', '4:C r', '4:P']);
      final out = applyMove(board, const Move(4, 2));
      final woke = out.events.whereType<BirdWoke>().map((e) => e.branch);
      expect(out.flocks.single.branch, 2);
      expect(woke, unorderedEquals([0, 4]));
      expect((out.board[0].pieces.single as Bird).asleep, isFalse);
      expect((out.board[4].pieces.single as Bird).asleep, isFalse);
      expect((out.board[1].pieces.single as Bird).asleep, isTrue);
      expect((out.board[3].pieces.single as Bird).asleep, isTrue);
      expect((out.board[5].pieces.single as Bird).asleep, isTrue);
    });

    test('row 0 has one neighbor', () {
      final board = boardOf(['4:', '4:', '4:', '4:']);
      expect(board.neighbors[0], [2]);
      expect(board.neighbors[2], [0]);
      expect(board.neighborsFollowRule, isTrue);
    });

    test('helper twig has no neighbors and wakes nobody', () {
      final base = boardOf(['4:R', '4:', '4:']).branches;
      final board = Board([
        ...base,
        Branch(capacity: 4, side: BranchSide.helper, row: 0),
      ]);
      expect(board.neighbors[3], isEmpty);
      expect(board.neighbors.every((n) => !n.contains(3)), isTrue);
    });
  });

  group('eggs', () {
    test('an egg hatches the instant it is exposed at the tip', () {
      final board = boardOf(['4:eb r', '4:']);
      final out = applyMove(board, const Move(0, 1));
      expect(out.board[0].pieces.single, const Bird(Species.bluebird));
      expect(out.events.whereType<EggHatched>().single.species,
          Species.bluebird);
    });

    test('an egg is never movable and blocks birds beneath it', () {
      final board = boardOf(['4:r eb', '4:']);
      expect(movableRunLength(board[0]), 0);
    });

    test('exposing an egg can chain hatch, flock and wake', () {
      final board = boardOf(['4:F', '4:', '4:b b eb r', '4:', '4:b']);
      final out = applyMove(board, const Move(2, 1));
      expect(out.board[2].pieces.length, 3);
      final out2 = applyMove(out.board, const Move(4, 2));
      final kinds = out2.events.map((e) => e.runtimeType).toList();
      expect(kinds, [BirdsMoved, FlockCompleted, BirdWoke]);
      expect((out2.board[0].pieces.single as Bird).asleep, isFalse);
    });

    test('chick completes the flock and wakes the neighbor', () {
      final board = boardOf(['4:F', '4:', '4:b b b eb', '4:']);
      expect(board[2].tip, isA<Egg>());
      final settled = settle(board);
      final kinds = settled.events.map((e) => e.runtimeType).toList();
      expect(kinds, [EggHatched, FlockCompleted, BirdWoke]);
      expect(settled.board[2].isEmpty, isTrue);
      expect((settled.board[0].pieces.single as Bird).asleep, isFalse);
    });
  });
}
