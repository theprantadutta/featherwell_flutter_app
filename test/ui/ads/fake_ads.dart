import 'package:featherwell_flutter_app/services/ads/ad_service.dart';
import 'package:flutter/foundation.dart';

/// Scriptable ads: every show returns [next] and is recorded.
final class FakeAds implements AdService {
  FakeAds({this.next = RewardedOutcome.rewarded, this.riLoaded = true});

  RewardedOutcome next;
  bool riLoaded;
  bool _removeAds = false;
  int inits = 0;
  int flushes = 0;
  int lastAdMs = 0;
  final List<String> rewardedShows = [];
  final List<String> riShows = [];

  @override
  Future<void> init() async => inits++;
  @override
  final ValueListenable<bool> enabled = ValueNotifier(true);
  @override
  set removeAds(bool value) => _removeAds = value;
  @override
  bool get rewardedInterstitialAllowed => !_removeAds;
  @override
  bool get rewardedInterstitialReady => rewardedInterstitialAllowed && riLoaded;
  @override
  int get lastFullScreenAdMs => lastAdMs;
  @override
  final ValueNotifier<bool> rewardedReady = ValueNotifier(true);
  int preloads = 0;
  @override
  void preload() => preloads++;
  @override
  Future<RewardedOutcome> showRewardedOrWait({required String placement}) async {
    rewardedShows.add(placement);
    return next;
  }

  @override
  Future<RewardedOutcome> showRewardedInterstitial({required String placement}) async {
    riShows.add(placement);
    return next;
  }

  @override
  bool get privacyOptionsRequired => true;
  @override
  Future<bool> showPrivacyOptions() async => true;
  @override
  void flushStats() => flushes++;
}
