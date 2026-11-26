import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/ads/ad_service.dart';
import '../services/ads/google_ad_service.dart';
import 'analytics.dart';
import 'purchases_stub.dart';

/// The real ad service; `ad_load_stats` flushes whenever the app is hidden.
AdService createGoogleAds(Ref ref) {
  final ads = GoogleAdService(log: (name, params) => ref.read(analyticsProvider).log(name, params))
    ..removeAds = ref.read(removeAdsProvider);
  ref.listen(removeAdsProvider, (_, next) => ads.removeAds = next);
  final lifecycle = AppLifecycleListener(onHide: ads.flushStats);
  ref.onDispose(lifecycle.dispose);
  return ads;
}
