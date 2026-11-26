/// Free hints per local day: 3, or 5 with Remove Ads. Levels 1–15 are always
/// free and don't use the allowance. Hints never cost feathers.
abstract final class HintRules {
  static const freePerDay = 3;
  static const freePerDayRemoveAds = 5;
  static const noFillExtraPerDay = 3;
  static const freeThroughLevel = 15;
}

int freeHintsLeft({required int usedToday, required bool removeAds}) {
  final cap = removeAds ? HintRules.freePerDayRemoveAds : HintRules.freePerDay;
  return usedToday >= cap ? 0 : cap - usedToday;
}

bool hintIsFree(
        {required int levelId, required int usedToday, required bool removeAds}) =>
    levelId <= HintRules.freeThroughLevel ||
    freeHintsLeft(usedToday: usedToday, removeAds: removeAds) > 0;
