import 'board.dart';

enum Biome { meadow, blossom, autumn }

final class LevelDef {
  const LevelDef({
    required this.id,
    required this.biome,
    required this.board,
    required this.minMoves,
    required this.difficulty,
  });

  final int id;
  final Biome biome;
  final Board board;
  final int minMoves;
  final double difficulty;
}
