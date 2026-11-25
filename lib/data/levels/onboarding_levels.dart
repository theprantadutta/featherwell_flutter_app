import '../../engine/model/board.dart';
import '../../engine/model/level.dart';
import '../../engine/notation.dart';

/// A hand-tuned level. [minMoves] and [difficulty] are verified by tests.
final class HandLevel {
  const HandLevel(this.id, this.branches,
      {required this.minMoves,
      required this.difficulty,
      this.biome = Biome.meadow});

  final int id;
  final Biome biome;
  final List<String> branches;
  final int minMoves;
  final double difficulty;

  Board get board => parseBoard(branches);

  LevelDef toLevel() => LevelDef(
        id: id,
        biome: biome,
        board: board,
        minMoves: minMoves,
        difficulty: difficulty,
      );
}

/// Sunny Meadow onboarding. Level 1's first flock completes on the first move.
const onboardingLevels = <HandLevel>[
  HandLevel(1, ['4:r r r', '4:b b b r', '4:b'], minMoves: 2, difficulty: 2.9),
  HandLevel(2, ['4:b r r', '4:r b b', '4:r b', '4:'],
      minMoves: 4, difficulty: 5.4),
  HandLevel(3, ['4:r b r', '4:b f b', '4:f r f', '4:f r b', '4:'],
      minMoves: 9, difficulty: 8.1),
  HandLevel(4, ['4:f b r', '4:r f b', '4:b r f', '4:r b f', '4:'],
      minMoves: 9, difficulty: 8.1),
  HandLevel(5, ['4:p r b f', '4:f p r b', '4:b f p r', '4:r b f p', '4:', '4:'],
      minMoves: 13, difficulty: 14.3),
  HandLevel(6, ['4:p r p b', '4:f b r', '4:r f p', '4:b p f b', '4:r f', '4:'],
      minMoves: 13, difficulty: 14.3),
  HandLevel(7, [
    '4:c p r b', '4:f c b r', '4:p f c r', '4:b r p f', '4:c b f p', '4:', '4:',
  ], minMoves: 16, difficulty: 14.0),
  HandLevel(8, [
    '4:o r b f', '4:p c o r', '4:b f p c', '4:r o c b', '4:f p r o',
    '4:c b f p', '4:', '4:',
  ], minMoves: 20, difficulty: 20.2),
  HandLevel(9, [
    '4:r r o b', '4:p c b f', '4:f o c r', '4:b p f o', '4:c r p',
    '4:o b c f', '4:p', '4:',
  ], minMoves: 18, difficulty: 17.2),
  HandLevel(10, [
    '4:o c r b', '4:f p o c', '4:b r f p', '4:c o b r', '4:p f c o',
    '4:r b p f', '4:',
  ], minMoves: 21, difficulty: 23.2),
];
