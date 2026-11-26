import 'dart:typed_data';

import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/branch.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:flutter_test/flutter_test.dart';

LevelDef _level(int id, Biome biome, List<String> branches,
        {int min = 9, double difficulty = 12.34}) =>
    LevelDef(
      id: id,
      biome: biome,
      board: parseBoard(branches),
      minMoves: min,
      difficulty: difficulty,
    );

LevelSet _set() => LevelSet(
      levelSetVersion: 3,
      kind: LevelSetKind.campaign,
      seed: 20261126,
      levels: [
        _level(1, Biome.meadow, ['4:r r r', '4:b b b r', '4:b'], min: 2, difficulty: 2.9),
        _level(31, Biome.blossom, ['4:o r b', '4:f R', '4:o o b', '4:r f', '4:f b b r', '4:o F']),
        _level(81, Biome.autumn, ['4:r p', '4:r p b', '4:p', '4:b r b', '4:f ef f f', '4:ep r b']),
        _level(150, Biome.autumn, [
          '4:r b', '2:f', '3:p c', '4:o', '4:', '4:R', '4:eb c', '4:f',
          '4:c', '4:', '3:', '2:o',
        ], min: 40, difficulty: 655.35),
      ],
    );

void _expectSame(LevelSet a, LevelSet b) {
  expect(b.formatVersion, a.formatVersion);
  expect(b.levelSetVersion, a.levelSetVersion);
  expect(b.kind, a.kind);
  expect(b.seed, a.seed);
  expect(b.levels.length, a.levels.length);
  for (var i = 0; i < a.levels.length; i++) {
    final x = a.levels[i], y = b.levels[i];
    expect(y.id, x.id);
    expect(y.biome, x.biome);
    expect(y.minMoves, x.minMoves);
    expect(y.difficulty, closeTo(x.difficulty, 0.005));
    expect(y.board, x.board);
    expect(y.board.neighbors, x.board.neighbors);
  }
}

void main() {
  test('round trips twigs, sleepers, eggs and 12 branches', () {
    final set = _set();
    _expectSame(set, decodeLevelSet(encodeLevelSet(set)));
  });

  test('encoding is byte-for-byte deterministic', () {
    expect(encodeLevelSet(_set()), encodeLevelSet(_set()));
    final once = encodeLevelSet(_set());
    expect(encodeLevelSet(decodeLevelSet(once)), once);
  });

  test('daily kind round trips', () {
    final set = LevelSet(
        levelSetVersion: 1, kind: LevelSetKind.daily, seed: 7, levels: _set().levels);
    expect(decodeLevelSet(encodeLevelSet(set)).kind, LevelSetKind.daily);
  });

  test('golden bytes for a tiny set', () {
    final set = LevelSet(
      levelSetVersion: 0x0102,
      kind: LevelSetKind.daily,
      seed: 0x0A0B0C0D,
      levels: [
        LevelDef(
          id: 0x0203,
          biome: Biome.blossom,
          board: Board([
            Branch(capacity: 2, side: BranchSide.right, row: 1,
                pieces: parseBranch('2:R ef', side: BranchSide.right, row: 1).pieces),
          ]),
          minMoves: 5,
          difficulty: 1.5,
        ),
      ],
    );
    expect(encodeLevelSet(set), [
      0x46, 0x57, 0x4C, 0x56, // magic
      0x01, // format
      0x02, 0x01, // levelSetVersion
      0x01, // kind daily
      0x0D, 0x0C, 0x0B, 0x0A, // seed
      0x01, 0x00, // count
      0x03, 0x02, // id
      0x01, // biome blossom
      0x05, // minMoves
      0x96, 0x00, // difficulty 150
      0x01, // branches
      0x01, 0x01, 0x02, 0x02, // side right, row 1, capacity 2, 2 pieces
      0x10, // sleeping robin
      0x22, // finch egg
    ]);
  });

  group('rejects malformed data', () {
    final good = encodeLevelSet(_set());
    Uint8List mutate(int index, int value) =>
        Uint8List.fromList(good)..[index] = value;

    test('bad magic', () {
      expect(() => decodeLevelSet(mutate(0, 0x41)), throwsFormatException);
    });
    test('unknown format version', () {
      expect(() => decodeLevelSet(mutate(4, 2)), throwsFormatException);
    });
    test('unknown kind', () {
      expect(() => decodeLevelSet(mutate(7, 9)), throwsFormatException);
    });
    test('truncated', () {
      for (final cut in [0, 3, 10, good.length - 1]) {
        expect(() => decodeLevelSet(Uint8List.sublistView(good, 0, cut)),
            throwsFormatException);
      }
    });
    test('trailing bytes', () {
      expect(() => decodeLevelSet(Uint8List.fromList([...good, 0])),
          throwsFormatException);
    });
    test('unknown biome', () {
      expect(() => decodeLevelSet(mutate(16, 7)), throwsFormatException);
    });
    test('bad piece byte', () {
      final tiny = encodeLevelSet(LevelSet(
        levelSetVersion: 1,
        kind: LevelSetKind.campaign,
        seed: 1,
        levels: [_level(1, Biome.meadow, ['4:r'])],
      ));
      final last = tiny.length - 1;
      expect(() => decodeLevelSet(Uint8List.fromList(tiny)..[last] = 0x0F),
          throwsFormatException);
      expect(() => decodeLevelSet(Uint8List.fromList(tiny)..[last] = 0x30),
          throwsFormatException);
    });
    test('pieces exceed capacity', () {
      final tiny = encodeLevelSet(LevelSet(
        levelSetVersion: 1,
        kind: LevelSetKind.campaign,
        seed: 1,
        levels: [_level(1, Biome.meadow, ['2:r'])],
      ));
      final capacityAt = tiny.length - 3;
      expect(() => decodeLevelSet(Uint8List.fromList(tiny)..[capacityAt] = 0),
          throwsFormatException);
    });
  });
}
