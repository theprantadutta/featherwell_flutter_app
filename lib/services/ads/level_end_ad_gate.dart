/// Why the after-level rewarded interstitial did or didn't play (`level_end_ad` outcome).
abstract final class LevelEndAdOutcome {
  static const adsOff = 'skipped_ads_off';
  static const grace = 'skipped_grace';
  static const cap = 'skipped_cap';
  static const notLoaded = 'no_fill';
  static const declined = 'declined';
  static const shown = 'shown';
}

/// Caps for the rewarded interstitial after a level or a Daily Song.
abstract final class LevelEndAdRules {
  static const firstLevel = 10;
  static const everyNth = 2;
  static const gapMs = 90 * 1000;
  static const firstSessionGraceLevels = 5;
}

/// Pure decision: null means offer it, otherwise the skip outcome.
String? levelEndAdSkip({
  required bool adsEnabled,
  required bool daily,
  required int levelId,
  required bool firstSession,
  required int sessionCompletions,
  required int completionsSinceAd,
  required int msSinceFullScreenAd,
  required bool afterRestartOrResume,
  required bool loaded,
  bool platformOn = true,
  int firstLevel = LevelEndAdRules.firstLevel,
  int everyNth = LevelEndAdRules.everyNth,
  int gapMs = LevelEndAdRules.gapMs,
}) {
  if (!adsEnabled || !platformOn) return LevelEndAdOutcome.adsOff;
  if (!daily && levelId < firstLevel) return LevelEndAdOutcome.grace;
  if (firstSession && sessionCompletions <= LevelEndAdRules.firstSessionGraceLevels) {
    return LevelEndAdOutcome.grace;
  }
  if (afterRestartOrResume) return LevelEndAdOutcome.cap;
  if (completionsSinceAd + 1 < everyNth) return LevelEndAdOutcome.cap;
  if (msSinceFullScreenAd < gapMs) return LevelEndAdOutcome.cap;
  if (!loaded) return LevelEndAdOutcome.notLoaded;
  return null;
}
