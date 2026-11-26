import 'package:featherwell_flutter_app/data/levels/level_codec.dart';
import 'package:featherwell_flutter_app/engine/model/board.dart';
import 'package:featherwell_flutter_app/engine/model/level.dart';
import 'package:featherwell_flutter_app/engine/notation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/level_validation.dart';

LevelDef _level(int id, List<String> branches,
        {int minMoves = 2, double difficulty = 3, Biome? biome}) =>
    LevelDef(
      id: id,
      biome: biome ?? expectedBiome(id),
      board: parseBoard(branches),
      minMoves: minMoves,
      difficulty: difficulty,
    );

const _ok = ['4:r r r', '4:b b b r', '4:b'];

void main() {
  test('a valid level passes, including the re-solve', () {
    expect(validateLevel(_level(1, _ok)), isEmpty);
  });

  test('planted level violations are caught', () {
    expect(validateLevel(_level(1, _ok, minMoves: 3)).single,
        contains('stored minMoves 3'));
    expect(validateLevel(_level(1, ['4:r r r', '4:b b b eb', '4:r'])),
        contains(contains('egg starts at a tip')));
    expect(validateLevel(_level(1, ['4:r r r r', '4:b b b', '4:b'])),
        contains(contains('flock starts complete')));
    expect(validateLevel(_level(1, ['4:r r r', '4:b b b r', '4:b b'])),
        contains(contains('one flock')));
    expect(validateLevel(_level(1, ['2:r b', '2:b r'], minMoves: 0)),
        contains(contains('not provably solvable')));
    final nine = _level(1, [..._ok, '4:', '4:', '4:', '4:', '4:', '4:']);
    expect(validateLevel(nine, resolve: false),
        contains(contains('9 branches')));
    final base = parseBoard(_ok);
    final badNeighbors = LevelDef(
      id: 1,
      biome: Biome.meadow,
      board: Board(base.branches, neighbors: const [[1], [0], []]),
      minMoves: 2,
      difficulty: 3,
    );
    expect(validateLevel(badNeighbors, resolve: false),
        contains(contains('neighbor lists')));
  });

  test('mechanics before their biome are caught', () {
    final set = LevelSet(
      levelSetVersion: 1,
      kind: LevelSetKind.campaign,
      seed: 1,
      levels: [
        _level(1, ['4:r r r', '4:b b b r', '2:b']),
        _level(2, ['4:r r R', '4:b b b r', '4:b']),
        _level(3, ['4:r r', '4:b b b r', '4:b er']),
      ],
    );
    final problems = validateCampaign(set, resolve: false);
    expect(problems, contains(contains('level 1: twig before 16')));
    expect(problems, contains(contains('level 2: sleeper before 31')));
    expect(problems, contains(contains('level 3: egg before 81')));
    expect(problems, contains(contains('expected 150')));
  });

  group('curve', () {
    List<double> smooth() => [for (var i = 0; i < 40; i++) 5 + i * 0.5];

    test('a smooth ramp with breathers passes', () {
      final s = smooth();
      s[24] = s[23] * 0.75;
      s[34] = s[33] * 0.75;
      expect(validateCurve(s), isEmpty);
    });

    test('a big jump in the first 20 is caught', () {
      final s = smooth();
      s[24] = s[23] * 0.75;
      s[34] = s[33] * 0.75;
      s[10] = s[9] + 6;
      expect(validateCurve(s), contains(contains('level 11: jump')));
    });

    test('a window without a breather is caught', () {
      final s = smooth();
      s[24] = s[23] * 0.75;
      expect(validateCurve(s), contains(contains('levels 31-40: no breather')));
    });

    test('a too-deep dip is not a breather', () {
      final s = smooth();
      s[24] = s[23] * 0.3;
      s[34] = s[33] * 0.75;
      expect(validateCurve(s), contains(contains('levels 21-30')));
    });
  });

  test('a daily board copied from the campaign is caught', () {
    final campaign = LevelSet(
      levelSetVersion: 1,
      kind: LevelSetKind.campaign,
      seed: 1,
      levels: [_level(1, _ok, difficulty: 10)],
    );
    final daily = LevelSet(
      levelSetVersion: 1,
      kind: LevelSetKind.daily,
      seed: 2,
      levels: [_level(0, _ok, difficulty: 12, biome: Biome.meadow)],
    );
    final problems = validateDaily(daily, campaign, resolve: false);
    expect(problems, contains(contains('same board as a campaign level')));
    expect(problems, contains(contains('not below the campaign peak')));
    expect(problems, contains(contains('expected >= 400')));
  });

  test('sleepers or eggs in a daily are caught', () {
    final campaign = LevelSet(
      levelSetVersion: 1,
      kind: LevelSetKind.campaign,
      seed: 1,
      levels: [_level(1, _ok, difficulty: 40)],
    );
    final daily = LevelSet(
      levelSetVersion: 1,
      kind: LevelSetKind.daily,
      seed: 2,
      levels: [
        _level(0, ['4:r r R', '4:b b b r', '4:b'], biome: Biome.meadow),
        _level(1, ['4:r r', '4:b b b r', '4:b er'], biome: Biome.meadow),
      ],
    );
    final problems = validateDaily(daily, campaign, resolve: false);
    expect(problems, contains(contains('daily 0: dailies use core rules')));
    expect(problems, contains(contains('daily 1: dailies use core rules')));
  });
}
