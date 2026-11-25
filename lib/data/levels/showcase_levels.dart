import '../../engine/model/level.dart';
import 'onboarding_levels.dart';

/// Developer showcase boards for each mechanic and biome (ids 901+), until the
/// generator lands in Phase 6. Numbers are verified by tests.
const showcaseLevels = <HandLevel>[
  HandLevel(901,
      ['4:f f b', '4:b r b', '4:r f', '4:p p b', '4:p r', '3:f r', '2:p'],
      minMoves: 10, difficulty: 18.2),
  HandLevel(902, ['4:o r b', '4:f R', '4:o o b', '4:r f', '4:f b b r', '4:o F'],
      minMoves: 12, difficulty: 14.9, biome: Biome.blossom),
  HandLevel(903, ['4:r p', '4:r p b', '4:p', '4:b r b', '4:f ef f f', '4:ep r b'],
      minMoves: 11, difficulty: 19.3, biome: Biome.autumn),
  HandLevel(904, [
    '4:o', '4:c f r b', '4:f B r', '4:c o', '4:c r o c', '4:o', '4:r eb ef f',
    '3:b',
  ], minMoves: 16, difficulty: 34.0, biome: Biome.autumn),
];
