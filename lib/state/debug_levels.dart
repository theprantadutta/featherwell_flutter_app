import '../engine/generator/dealer.dart';
import '../engine/generator/pcg32.dart';
import '../engine/model/level.dart';
import '../engine/model/species.dart';

/// Developer-only stress board: 40 birds on 12 branches, for frame timing.
LevelDef stressLevel() {
  final rng = Pcg32(4040);
  const spec = DealSpec(
    species: [
      Species.robin,
      Species.bluebird,
      Species.finch,
      Species.parakeet,
      Species.cardinal,
    ],
    flocksPerSpecies: 2,
    capacities: [4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4, 4],
  );
  while (true) {
    final board = deal(spec, rng);
    if (board != null) {
      return LevelDef(
          id: 999, biome: Biome.meadow, board: board, minMoves: 40, difficulty: 0);
    }
  }
}
