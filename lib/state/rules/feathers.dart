import '../../engine/model/phase.dart';

/// Feather payouts (cosmetic-only currency).
abstract final class FeatherRules {
  static const threeStarBonus = 10;
  static const daily = 40;
  static const streakReward = 100;
  static const streakDays = 7;
  static const starterGift = 100;
  static const starterGiftLevel = 5;
}

/// 1 per bird (4 per flock) + 10 for 3★ on a first clear; replays pay half the
/// per-bird feathers and no bonus.
int featherPayout({required int birds, required int stars, required bool firstClear}) {
  if (!firstClear) return birds ~/ 2;
  return birds + (stars == 3 ? FeatherRules.threeStarBonus : 0);
}

/// Extra feathers on a first clear for harder levels (difficulty from the level catalog, see docs/curve.md).
int difficultyBonus(double difficulty) => switch (difficulty) {
      < 15 => 0,
      < 25 => 5,
      < 35 => 10,
      _ => 15,
    };

/// The chest at the end of each phase: feathers plus a themed outfit if it isn't owned yet.
abstract final class PhaseRewards {
  static int chestFeathers(Phase phase) => switch (phase) {
        Phase.hatchling => 50,
        Phase.fledgling => 100,
        Phase.songbird => 150,
        Phase.chorus => 200,
        Phase.flockLeader => 250,
        Phase.maestro => 400,
      };

  /// Feather-shop item ids that match each phase's scenery.
  static String chestItem(Phase phase) => switch (phase) {
        Phase.hatchling => 'beanie-meadow',
        Phase.fledgling => 'sun-hat-meadow',
        Phase.songbird => 'flower-crown-blossom',
        Phase.chorus => 'bow-blossom',
        Phase.flockLeader => 'scarf-autumn',
        Phase.maestro => 'party-hat-night',
      };

  static String giftKey(Phase phase) => 'phase-chest:${phase.name}';
}
