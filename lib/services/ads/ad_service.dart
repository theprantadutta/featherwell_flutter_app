import 'package:flutter/foundation.dart';

/// How a rewarded watch ended. Only [rewarded] grants anything.
enum RewardedOutcome { rewarded, dismissedEarly, unavailable }

/// The two formats Featherwell shows: rewarded (player-chosen) and a rewarded
/// interstitial after levels behind our own intro card.
abstract interface class AdService {
  /// UMP consent (+ ATT on iOS), SDK start and staggered preloads. Never throws.
  Future<void> init();

  /// False without consent, before init, or on unsupported platforms.
  ValueListenable<bool> get enabled;

  /// Remove Ads turns off the rewarded interstitial only.
  set removeAds(bool value);
  bool get rewardedInterstitialAllowed;
  bool get rewardedInterstitialReady;

  /// Refills a missing ad now (skipping any retry backoff) without touching consent, so it is safe mid-level.
  void preload();

  /// True while a rewarded ad is loaded and waiting, so offers can show it instantly.
  ValueListenable<bool> get rewardedReady;

  /// Wall-clock ms of the last full-screen ad (0 if none this session).
  int get lastFullScreenAdMs;

  /// Shows a rewarded ad, waiting up to 4 s for a fill. Completes once.
  Future<RewardedOutcome> showRewardedOrWait({required String placement});

  /// Shows the loaded rewarded interstitial (the intro card already ran).
  Future<RewardedOutcome> showRewardedInterstitial({required String placement});

  /// UMP needs a "Privacy choices" entry point in Settings.
  bool get privacyOptionsRequired;
  Future<bool> showPrivacyOptions();

  /// Sends `ad_load_stats`; called when the app goes to the background.
  void flushStats();
}

/// No ads: tests and platforms without the SDK.
final class NoAdService implements AdService {
  NoAdService();

  @override
  Future<void> init() async {}
  @override
  final ValueListenable<bool> enabled = ValueNotifier(false);
  @override
  set removeAds(bool value) {}
  @override
  bool get rewardedInterstitialAllowed => false;
  @override
  bool get rewardedInterstitialReady => false;
  @override
  final ValueListenable<bool> rewardedReady = ValueNotifier(false);
  @override
  void preload() {}
  @override
  int get lastFullScreenAdMs => 0;
  @override
  Future<RewardedOutcome> showRewardedOrWait({required String placement}) async =>
      RewardedOutcome.unavailable;
  @override
  Future<RewardedOutcome> showRewardedInterstitial({required String placement}) async =>
      RewardedOutcome.unavailable;
  @override
  bool get privacyOptionsRequired => false;
  @override
  Future<bool> showPrivacyOptions() async => false;
  @override
  void flushStats() {}
}
