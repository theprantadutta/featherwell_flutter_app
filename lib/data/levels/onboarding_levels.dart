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

/// Sunny Meadow onboarding (1-15): no mechanics, zero dead ends, one new
/// species at most per level, and a smooth curve into the twig levels.
const onboardingLevels = <HandLevel>[
  HandLevel(1, ['4:r r r', '4:b b b r', '4:b'], minMoves: 2, difficulty: 2.9),
  HandLevel(2, ['4:b r r', '4:r b b', '4:r b', '4:'],
      minMoves: 4, difficulty: 5.4),
  HandLevel(3, ['4:r b r', '4:b f b', '4:f r f', '4:f r b', '4:'],
      minMoves: 9, difficulty: 8.1),
  HandLevel(4, ['4:b', '4:f f r', '4:r f b', '4:b r b', '4:f r'],
      minMoves: 8, difficulty: 11.6),
  HandLevel(5, ['4:p r b f', '4:f p r b', '4:b f p r', '4:r b f p', '4:', '4:'],
      minMoves: 13, difficulty: 14.3),
  HandLevel(6, [
    '4:c f', '4:p r f b', '4:f p p c', '4:r r', '4:b f', '4:c p c b', '4:b r',
  ], minMoves: 13, difficulty: 16.5),
  HandLevel(7, [
    '4:c', '4:f r p', '4:f b b', '4:f r', '4:b p p b', '4:r p c', '4:f c c r',
  ], minMoves: 13, difficulty: 18.5),
  HandLevel(8, [
    '4:o r b f', '4:p c o r', '4:b f p c', '4:r o c b', '4:f p r o',
    '4:c b f p', '4:', '4:',
  ], minMoves: 20, difficulty: 20.2),
  HandLevel(9, [
    '4:c b f', '4:b p', '4:o f r f', '4:r r p', '4:c f c', '4:p o p c',
    '4:b r', '4:o b o',
  ], minMoves: 18, difficulty: 21.2),
  HandLevel(10, [
    '4:o', '4:p f c', '4:r r b', '4:p c r', '4:c o p b', '4:b o p',
    '4:f c r f', '4:b o f',
  ], minMoves: 17, difficulty: 22.7),
  HandLevel(11, [
    '4:f p', '4:o b b f', '4:b r', '4:c o c', '4:r c o', '4:p f p',
    '4:b r p', '4:c r f o',
  ], minMoves: 17, difficulty: 22.7),
  HandLevel(12, [
    '4:b p c', '4:b b f c', '4:f r f', '4:c f', '4:b o r', '4:r p',
    '4:p o p r', '4:o o c',
  ], minMoves: 16, difficulty: 22.2),
  HandLevel(13, [
    '4:c b p b', '4:o', '4:b f c', '4:o f r', '4:p o f c', '4:r p',
    '4:r o p', '4:b f c r',
  ], minMoves: 19, difficulty: 25.7),
  HandLevel(14, [
    '4:f c b', '4:c o f', '4:f o b', '4:c r c o', '4:o p', '4:b r b r',
    '4:p p', '4:f p r',
  ], minMoves: 18, difficulty: 25.2),
  HandLevel(15, [
    '4:c c o', '4:f f b', '4:o c p r', '4:p f b', '4:r b r', '4:p b r p',
    '4:f o', '4:c o',
  ], minMoves: 17, difficulty: 26.7),
];
