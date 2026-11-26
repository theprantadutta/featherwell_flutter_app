import 'package:flutter/foundation.dart';

/// Ad unit ids: release builds use Featherwell's units; debug and profile builds
/// always use Google's test units.
abstract final class AdConfig {
  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  static const _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';
  static const _testRewardedIos = 'ca-app-pub-3940256099942544/1712485313';
  static const _testRewardedInterstitialAndroid = 'ca-app-pub-3940256099942544/5354046379';
  static const _testRewardedInterstitialIos = 'ca-app-pub-3940256099942544/6978759866';

  // Featherwell's release units (ad unit ids ship inside every app anyway).
  static const _rewardedAndroid = 'ca-app-pub-9242904787767394/3704704922';
  static const _rewardedIos = 'ca-app-pub-9242904787767394/5017786596';
  static const _rewardedInterstitialAndroid = 'ca-app-pub-9242904787767394/7260806557';
  static const _rewardedInterstitialIos = 'ca-app-pub-9242904787767394/1293009055';

  // Created but not shown yet: the owner runs rewarded formats only for now.
  static const unusedBannerAndroid = 'ca-app-pub-9242904787767394/1653256656';
  static const unusedBannerIos = 'ca-app-pub-9242904787767394/4087848304';
  static const unusedInterstitialAndroid = 'ca-app-pub-9242904787767394/5615397448';
  static const unusedInterstitialIos = 'ca-app-pub-9242904787767394/7068527026';
  static const unusedAppOpenAndroid = 'ca-app-pub-9242904787767394/9961836561';
  static const unusedAppOpenIos = 'ca-app-pub-9242904787767394/4849110687';

  static String _pick(String release, String test) =>
      kReleaseMode && release.isNotEmpty ? release : test;

  static String get rewarded => _ios
      ? _pick(_rewardedIos, _testRewardedIos)
      : _pick(_rewardedAndroid, _testRewardedAndroid);

  static String get rewardedInterstitial => _ios
      ? _pick(_rewardedInterstitialIos, _testRewardedInterstitialIos)
      : _pick(_rewardedInterstitialAndroid, _testRewardedInterstitialAndroid);
}
