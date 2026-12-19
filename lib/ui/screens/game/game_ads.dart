import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../services/ads/ad_service.dart';
import '../../../state/ads.dart';
import '../../../state/tuning.dart';
import '../../ads/rewarded.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../theme/app_theme.dart';

/// Ad bookkeeping for one game screen: restarts on this level (skip offer)
/// and whether the attempt was interrupted (no after-level ad then).
mixin GameAds<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  int restartsHere = 0;
  bool _interrupted = false;
  AppLifecycleListener? _adsLifecycle;

  bool get canSkipLevel => restartsHere >= ref.read(tuningProvider).skipAfterRestarts;

  /// A restart or a trip to the background this attempt skips the after-level ad.
  bool get attemptInterrupted => _interrupted || restartsHere > 0;

  void initGameAds() {
    _adsLifecycle = AppLifecycleListener(onHide: () => _interrupted = true);
  }

  void disposeGameAds() => _adsLifecycle?.dispose();

  void adsOnRestart() => restartsHere++;

  void adsOnLevelLoaded() {
    restartsHere = 0;
    _interrupted = false;
    // Load the end-of-level offers while the player solves, so "Double them" is ready on the card.
    ref.read(adActionsProvider).preload();
  }

  /// "Out of free hints": null if declined on the sheet, else the video outcome.
  Future<RewardedOutcome?> offerHintVideo({required bool reduceMotion}) async {
    final l10n = AppLocalizations.of(context);
    final watch = await showFeltModal<bool>(
      context,
      reduceMotion: reduceMotion,
      barrierDismissible: true,
      builder: (c) => FeltModalSheet(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.hintAdTitle,
                style: FeltTextStyles.of(c).title, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FeltButton(
              label: l10n.hintAdWatch,
              icon: 'video',
              expand: true,
              reduceMotion: reduceMotion,
              onPressed: () => Navigator.of(c).pop(true),
            ),
            const SizedBox(height: 10),
            FeltButton(
              label: l10n.notNow,
              variant: FeltButtonVariant.quiet,
              expand: true,
              reduceMotion: reduceMotion,
              onPressed: () => Navigator.of(c).pop(false),
            ),
          ],
        ),
      ),
    );
    if (watch != true || !mounted) {
      ref.read(adActionsProvider).logOffer(AdPlacement.hint, 'declined');
      return null;
    }
    return watchRewarded(context, ref, AdPlacement.hint, quietNoFill: true);
  }

  /// Rewarded video for [placement]; true when it paid out.
  Future<bool> watchFor(String placement) async =>
      await watchRewarded(context, ref, placement) == RewardedOutcome.rewarded;
}
