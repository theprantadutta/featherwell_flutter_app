import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:app_tracking_transparency/app_tracking_transparency.dart';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ad_load_stats.dart';
import 'ad_service.dart';

typedef AdEventLogger = void Function(String name, Map<String, Object> params);

/// google_mobile_ads with fail-closed consent,
/// staggered preloads, one buffered ad per format, grant-once rewards, backoff.
final class GoogleAdService implements AdService {
  GoogleAdService({required this.log});

  final AdEventLogger log;
  final _stats = AdLoadStats();
  final _enabled = ValueNotifier(false);

  static const _consentTimeout = Duration(seconds: 10);
  static const _rewardedWait = Duration(seconds: 4);
  static const _preloadStagger = Duration(milliseconds: 1500);
  static const _minBackoff = Duration(seconds: 15);
  static const _maxBackoff = Duration(minutes: 5);
  static const _earnGrace = Duration(milliseconds: 800);

  bool _sdkReady = false;
  bool _canRequestAds = false;
  bool _consentGathered = false;
  bool _privacyOptionsRequired = false;
  bool _removeAds = false;
  int _lastFullScreenAdMs = 0;

  RewardedAd? _rewarded;
  RewardedInterstitialAd? _rewardedInterstitial;
  bool _rewardedLoading = false;
  bool _riLoading = false;
  final _backoff = <String, Duration>{};
  final _retry = <String, Timer>{};
  final _rewardedReady = ValueNotifier(false);

  @override
  ValueListenable<bool> get rewardedReady => _rewardedReady;
  final List<Completer<void>> _rewardedWaiters = [];

  bool get _mobile => !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  void _refreshEnabled() => _enabled.value = _sdkReady && _canRequestAds && _mobile;

  @override
  ValueListenable<bool> get enabled => _enabled;

  bool _initStarted = false;

  /// Idempotent; called between levels and on Home so consent never interrupts
  /// a level. A later call retries a consent fetch that failed offline.
  @override
  Future<void> init() async {
    if (!_mobile) return;
    if (_initStarted) {
      await retryConsent();
      _topUp();
      return;
    }
    _initStarted = true;
    try {
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.t),
      );
      final sdk = MobileAds.instance.initialize();
      await _gatherConsent();
      await _attIfNeeded();
      await _refreshCanRequestAds();
      await sdk;
      _sdkReady = true;
    } on Object catch (e) {
      debugPrint('Ads init failed: $e');
    } finally {
      _refreshEnabled();
      if (_enabled.value) unawaited(_preloadAll());
    }
  }

  Future<void> _refreshCanRequestAds() async {
    try {
      _canRequestAds = await ConsentInformation.instance.canRequestAds();
    } on Object {
      _canRequestAds = false;
    }
  }

  /// Status fetch is time-limited (10 s); a form the player is reading is not.
  Future<void> _gatherConsent() async {
    final answered = Completer<void>();
    final done = Completer<void>();
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          if (!answered.isCompleted) answered.complete();
          try {
            await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
          } on Object {
            // The cached status still decides below.
          }
          _consentGathered = true;
          if (!done.isCompleted) done.complete();
        },
        (FormError error) {
          if (!answered.isCompleted) answered.complete();
          if (!done.isCompleted) done.complete();
        },
      );
      await answered.future.timeout(_consentTimeout, onTimeout: () {
        if (!done.isCompleted) done.complete();
      });
      await done.future;
      final status = await ConsentInformation.instance.getPrivacyOptionsRequirementStatus();
      _privacyOptionsRequired = status == PrivacyOptionsRequirementStatus.required;
    } on Object {
      _privacyOptionsRequired = false;
    }
  }

  Future<void> _attIfNeeded() async {
    if (!Platform.isIOS) return;
    try {
      if (await AppTrackingTransparency.trackingAuthorizationStatus ==
          TrackingStatus.notDetermined) {
        await AppTrackingTransparency.requestTrackingAuthorization();
      }
    } on Object {
      // ATT is optional; ads fall back to non-personalized.
    }
  }

  /// Called on app resume between levels: a consent fetch that failed offline
  /// gets another try once the network may be back.
  Future<void> retryConsent() async {
    if (_consentGathered || !_mobile) return;
    await _gatherConsent();
    await _refreshCanRequestAds();
    _refreshEnabled();
    if (_enabled.value) unawaited(_preloadAll());
  }

  // Once per level (open and card): skip a pending backoff so ads return as soon as the network does.
  @override
  void preload() {
    if (!_sdkReady) return;
    for (final format in const ['rewarded', 'rewarded_interstitial']) {
      _retry.remove(format)?.cancel();
    }
    _topUp();
  }

  // Refill a missing ad now unless a failed load is still backing off.
  void _topUp() {
    if (!_enabled.value) return;
    if (_retry['rewarded']?.isActive != true) _loadRewarded();
    if (_retry['rewarded_interstitial']?.isActive != true) _loadRewardedInterstitial();
  }

  Future<void> _preloadAll() async {
    _loadRewarded();
    await Future<void>.delayed(_preloadStagger);
    _loadRewardedInterstitial();
  }

  void _scheduleRetry(String format, void Function() load) {
    final next = _backoff[format] ?? _minBackoff;
    _retry[format]?.cancel();
    _retry[format] = Timer(next, load);
    _backoff[format] = Duration(
        milliseconds: math.min(next.inMilliseconds * 2, _maxBackoff.inMilliseconds));
  }

  void _filled(String format) {
    _stats.filled(format);
    _backoff.remove(format);
  }

  OnPaidEventCallback _paid(String format, String Function() placement) =>
      (ad, valueMicros, precision, currency) => log('ad_revenue', {
            'value_micros': valueMicros.round(),
            'currency': currency,
            'precision': precision.name,
            'format': format,
            'placement': placement(),
          });

  String _rewardedPlacement = 'unknown';
  String _riPlacement = 'unknown';

  void _loadRewarded() {
    if (!_enabled.value || _rewarded != null || _rewardedLoading) return;
    _rewardedLoading = true;
    _stats.requested('rewarded');
    RewardedAd.load(
      adUnitId: AdConfig.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedLoading = false;
          _filled('rewarded');
          ad.onPaidEvent = _paid('rewarded', () => _rewardedPlacement);
          _rewarded = ad;
          _rewardedReady.value = true;
          for (final w in List.of(_rewardedWaiters)) {
            if (!w.isCompleted) w.complete();
          }
        },
        onAdFailedToLoad: (error) {
          _rewardedLoading = false;
          _stats.failed('rewarded', error.code);
          _scheduleRetry('rewarded', _loadRewarded);
        },
      ),
    );
  }

  void _loadRewardedInterstitial() {
    if (!_enabled.value || _removeAds || _rewardedInterstitial != null || _riLoading) return;
    _riLoading = true;
    _stats.requested('rewarded_interstitial');
    RewardedInterstitialAd.load(
      adUnitId: AdConfig.rewardedInterstitial,
      request: const AdRequest(),
      rewardedInterstitialAdLoadCallback: RewardedInterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _riLoading = false;
          _filled('rewarded_interstitial');
          ad.onPaidEvent = _paid('rewarded_interstitial', () => _riPlacement);
          _rewardedInterstitial = ad;
        },
        onAdFailedToLoad: (error) {
          _riLoading = false;
          _stats.failed('rewarded_interstitial', error.code);
          _scheduleRetry('rewarded_interstitial', _loadRewardedInterstitial);
        },
      ),
    );
  }

  @override
  set removeAds(bool value) {
    _removeAds = value;
    if (value) {
      _rewardedInterstitial?.dispose();
      _rewardedInterstitial = null;
    } else {
      _loadRewardedInterstitial();
    }
  }

  @override
  bool get rewardedInterstitialAllowed => _enabled.value && !_removeAds;

  @override
  bool get rewardedInterstitialReady =>
      rewardedInterstitialAllowed && _rewardedInterstitial != null;

  @override
  int get lastFullScreenAdMs => _lastFullScreenAdMs;

  @override
  Future<RewardedOutcome> showRewardedOrWait({required String placement}) async {
    if (!_enabled.value) return RewardedOutcome.unavailable;
    if (_rewarded == null) {
      _loadRewarded();
      final waiter = Completer<void>();
      _rewardedWaiters.add(waiter);
      await waiter.future.timeout(_rewardedWait, onTimeout: () {});
      _rewardedWaiters.remove(waiter);
    }
    final ad = _rewarded;
    if (ad == null) return RewardedOutcome.unavailable;
    _rewarded = null;
    _rewardedReady.value = false;
    _rewardedPlacement = placement;
    return _show<RewardedAd>((c) => ad.fullScreenContentCallback = c,
        (onEarn) => ad.show(onUserEarnedReward: onEarn), after: _loadRewarded);
  }

  @override
  Future<RewardedOutcome> showRewardedInterstitial({required String placement}) async {
    final ad = _rewardedInterstitial;
    if (!rewardedInterstitialAllowed || ad == null) return RewardedOutcome.unavailable;
    _rewardedInterstitial = null;
    _riPlacement = placement;
    return _show<RewardedInterstitialAd>((c) => ad.fullScreenContentCallback = c,
        (onEarn) => ad.show(onUserEarnedReward: onEarn), after: _loadRewardedInterstitial);
  }

  /// Earn and dismiss arrive in either order; the reward is decided once.
  Future<RewardedOutcome> _show<T extends AdWithoutView>(
    void Function(FullScreenContentCallback<T>) attach,
    Future<void> Function(OnUserEarnedRewardCallback onEarn) show, {
    required void Function() after,
  }) async {
    final done = Completer<RewardedOutcome>();
    var earned = false;
    void finish(RewardedOutcome o) {
      if (!done.isCompleted) done.complete(o);
    }

    attach(FullScreenContentCallback<T>(
      onAdDismissedFullScreenContent: (a) {
        _lastFullScreenAdMs = DateTime.now().millisecondsSinceEpoch;
        a.dispose();
        after();
        if (earned) return finish(RewardedOutcome.rewarded);
        Future<void>.delayed(_earnGrace,
            () => finish(earned ? RewardedOutcome.rewarded : RewardedOutcome.dismissedEarly));
      },
      onAdFailedToShowFullScreenContent: (a, error) {
        a.dispose();
        after();
        finish(RewardedOutcome.unavailable);
      },
    ));
    try {
      await show((_, _) {
        earned = true;
        if (done.isCompleted) return;
        // The earn event can land after dismissal; the grace timer reads it.
      });
    } on Object {
      finish(RewardedOutcome.unavailable);
    }
    return done.future;
  }

  @override
  bool get privacyOptionsRequired => _privacyOptionsRequired;

  @override
  Future<bool> showPrivacyOptions() async {
    final shown = Completer<bool>();
    try {
      await ConsentForm.showPrivacyOptionsForm((FormError? error) {
        if (!shown.isCompleted) shown.complete(error == null);
      });
    } on Object {
      if (!shown.isCompleted) shown.complete(false);
    }
    final ok = await shown.future;
    await _refreshCanRequestAds();
    _refreshEnabled();
    _backoff.clear();
    if (_enabled.value) unawaited(_preloadAll());
    return ok;
  }

  @override
  void flushStats() {
    for (final params in _stats.drain()) {
      log('ad_load_stats', params);
    }
  }
}
