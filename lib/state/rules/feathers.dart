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
