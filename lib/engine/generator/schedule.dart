import '../model/level.dart';
import '../model/species.dart';

/// What one generated level slot asks the dealer for.
final class SlotSpec {
  const SlotSpec({
    required this.id,
    required this.biome,
    required this.species,
    required this.capacities,
    this.sleepers = 0,
    this.eggs = 0,
    this.breather = false,
    this.maxTrapRate = 1,
  });

  final int id;
  final Biome biome;
  final List<Species> species;

  /// Every branch, zigzag order (even left, odd right). At most 8 in v1.
  final List<int> capacities;
  final int sleepers;
  final int eggs;

  /// An easier level placed below the running average.
  final bool breather;

  /// Reject candidates with more dead ends than this.
  final double maxTrapRate;

  int get twigs => capacities.where((c) => c < Species.flockSize).length;
}

const _all = Species.values;
const _five = [
  Species.robin,
  Species.bluebird,
  Species.finch,
  Species.parakeet,
  Species.cardinal,
];

/// Campaign slots 16–150 (1–15 are hand-tuned). Biomes 30/50/70: Sunny Meadow
/// to 30 (thin twigs from 16), Blossom Grove 31–80 (sleepers from 31, alone for
/// 8 levels), Autumn Woods 81–150 (eggs from 81, alone for 8, then combined).
List<SlotSpec> campaignSlots() => [
      for (var id = 16; id <= 150; id++) campaignSlot(id),
    ];

/// A breather lands on every level ending in 5 from 25 on.
bool isBreather(int id) => id >= 25 && id % 10 == 5;

SlotSpec campaignSlot(int id) {
  final breather = isBreather(id);
  final species = breather ? _five : _all;
  if (id <= 30) {
    final capacities = id <= 19
        ? const [4, 4, 4, 4, 4, 4, 4, 2]
        : id <= 24
            ? const [4, 4, 4, 4, 4, 4, 4, 3]
            : const [4, 4, 4, 4, 4, 4, 3, 2];
    return SlotSpec(
      id: id,
      biome: Biome.meadow,
      species: species,
      capacities: breather ? const [4, 4, 4, 4, 4, 4, 4, 2] : capacities,
      breather: breather,
      maxTrapRate: id <= 20 ? 0.05 : 0.2,
    );
  }
  if (id <= 80) {
    final alone = id <= 38;
    return SlotSpec(
      id: id,
      biome: Biome.blossom,
      species: species,
      capacities: alone || breather
          ? const [4, 4, 4, 4, 4, 4, 4, 4]
          : id <= 60
              ? const [4, 4, 4, 4, 4, 4, 4, 3]
              : const [4, 4, 4, 4, 4, 4, 4, 2],
      sleepers: id <= 34 ? 1 : (id <= 60 || breather ? 2 : 3),
      breather: breather,
      maxTrapRate: alone ? 0.1 : 0.25,
    );
  }
  final alone = id <= 88;
  return SlotSpec(
    id: id,
    biome: Biome.autumn,
    species: species,
    capacities: alone || breather
        ? const [4, 4, 4, 4, 4, 4, 4, 4]
        : id <= 110
            ? const [4, 4, 4, 4, 4, 4, 4, 3]
            : const [4, 4, 4, 4, 4, 4, 4, 2],
    eggs: id <= 84 ? 1 : (id <= 120 || breather ? 2 : 3),
    sleepers: alone || breather ? 0 : (id <= 120 ? 1 : 2),
    breather: breather,
    maxTrapRate: alone ? 0.1 : 0.3,
  );
}

/// Daily Song slots: a rotating mix of every biome and mechanic, a little below
/// the campaign peak. Independent of the campaign (its own seed and ids).
List<SlotSpec> dailySlots(int count) => [
      for (var i = 0; i < count; i++) dailySlot(i),
    ];

SlotSpec dailySlot(int index) {
  final biome = Biome.values[index % 3];
  return switch (biome) {
    Biome.meadow => SlotSpec(
        id: index,
        biome: biome,
        species: _all,
        capacities: index.isEven
            ? const [4, 4, 4, 4, 4, 4, 4, 3]
            : const [4, 4, 4, 4, 4, 4, 3, 2],
        maxTrapRate: 0.25,
      ),
    Biome.blossom => SlotSpec(
        id: index,
        biome: biome,
        species: _all,
        capacities: const [4, 4, 4, 4, 4, 4, 4, 3],
        sleepers: 2,
        maxTrapRate: 0.25,
      ),
    Biome.autumn => SlotSpec(
        id: index,
        biome: biome,
        species: _all,
        capacities: const [4, 4, 4, 4, 4, 4, 4, 3],
        eggs: 2,
        sleepers: index % 6 == 2 ? 1 : 0,
        maxTrapRate: 0.25,
      ),
  };
}
