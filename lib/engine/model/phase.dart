import 'level.dart';

/// The campaign's six phases: a bird growing up, and a day moving on.
/// Presentation and rewards only; levels and their difficulty never change.
enum Phase {
  hatchling(1, 10, Biome.meadow),
  fledgling(11, 30, Biome.meadow),
  songbird(31, 55, Biome.blossom),
  chorus(56, 80, Biome.blossom),
  flockLeader(81, 115, Biome.autumn),
  maestro(116, 150, Biome.autumn);

  const Phase(this.first, this.last, this.biome);
  final int first;
  final int last;
  final Biome biome;

  int get length => last - first + 1;

  /// How many of this phase's levels are cleared when [highestCompleted] is the furthest clear.
  int clearedBy(int highestCompleted) => (highestCompleted - first + 1).clamp(0, length);

  Phase? get next => index + 1 < Phase.values.length ? Phase.values[index + 1] : null;

  /// The phase a campaign level belongs to; null outside 1–150 (showcase or daily boards).
  static Phase? of(int levelId) {
    for (final p in Phase.values) {
      if (levelId >= p.first && levelId <= p.last) return p;
    }
    return null;
  }
}
