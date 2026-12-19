import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/ads/ad_service.dart';
import '../../services/ads/level_end_ad_gate.dart';
import '../../state/ads.dart';
import '../../state/economy.dart';
import '../../state/tuning.dart';
import '../common/felt_snack.dart';
import '../felt/felt_button.dart';
import '../felt/felt_modal.dart';
import '../felt/svg_icon.dart';
import '../theme/app_theme.dart';
import 'tap_guard.dart';

/// After a level or a Daily Song: the capped rewarded interstitial behind our
/// own intro card (Google requires one). Returns the feathers it paid.
Future<int> runLevelEndAd(
  BuildContext context,
  WidgetRef ref, {
  required bool daily,
  required int levelId,
  required bool afterRestartOrResume,
  required bool reduceMotion,
}) async {
  final actions = ref.read(adActionsProvider);
  final skip = actions.levelEndDecision(
      daily: daily, levelId: levelId, afterRestartOrResume: afterRestartOrResume);
  if (skip != null) return 0;
  final l10n = AppLocalizations.of(context);
  final feathers = ref.read(tuningProvider).levelEndFeathers;
  final play = await showFeltModal<bool>(
    context,
    reduceMotion: reduceMotion,
    builder: (_) => LevelEndAdCard(
      feathers: feathers,
      reduceMotion: reduceMotion,
    ),
  );
  if (play != true || !context.mounted) {
    actions.logLevelEnd(LevelEndAdOutcome.declined, daily: daily, levelId: levelId);
    return 0;
  }
  await _curtain(context);
  final outcome = await actions.showLevelEnd(daily: daily);
  actions.logLevelEnd(
    outcome == RewardedOutcome.unavailable ? LevelEndAdOutcome.notLoaded : LevelEndAdOutcome.shown,
    daily: daily,
    levelId: levelId,
  );
  if (outcome != RewardedOutcome.rewarded) return 0;
  ref.read(walletProvider.notifier).earn(feathers,
      reason: 'ad', source: daily ? AdPlacement.dailyEnd : AdPlacement.levelEnd);
  if (context.mounted) showFeltSnack(context, l10n.homeFeathersEarned(feathers));
  return feathers;
}

/// A 0.7 s dim beat so the video never lands under a finger mid-tap.
Future<void> _curtain(BuildContext context) async {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final entry = OverlayEntry(
    builder: (_) => const ModalBarrier(dismissible: false, color: Color(0x88000000)),
  );
  overlay.insert(entry);
  await Future<void>.delayed(const Duration(milliseconds: 700));
  entry.remove();
}

/// "Watch a short video for +N feathers": plays itself after 5 s unless skipped.
class LevelEndAdCard extends StatefulWidget {
  const LevelEndAdCard({super.key, required this.feathers, required this.reduceMotion});

  final int feathers;
  final bool reduceMotion;

  static const countdown = 5;

  @override
  State<LevelEndAdCard> createState() => _LevelEndAdCardState();
}

class _LevelEndAdCardState extends State<LevelEndAdCard> {
  int _left = LevelEndAdCard.countdown;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_left <= 1) {
        t.cancel();
        Navigator.of(context).pop(true);
        return;
      }
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _close(bool play) {
    _timer?.cancel();
    Navigator.of(context).pop(play);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltModalSheet(
      child: TapGuard(
        delay: const Duration(milliseconds: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgIcon('video', size: 40, color: c.feather),
            const SizedBox(height: 10),
            Text(l10n.levelEndAdTitle,
                style: text.title.copyWith(color: c.ink), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(l10n.levelEndAdBody(widget.feathers),
                style: text.body.copyWith(color: c.inkMuted), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Semantics(
              liveRegion: true,
              child: Text(l10n.levelEndAdStarting(_left),
                  style: text.caption.copyWith(color: c.inkFaint)),
            ),
            const SizedBox(height: 16),
            FeltButton(
              label: l10n.levelEndAdWatchNow,
              icon: 'play',
              expand: true,
              reduceMotion: widget.reduceMotion,
              onPressed: () => _close(true),
            ),
            const SizedBox(height: 8),
            FeltButton(
              label: l10n.levelEndAdNoThanks,
              variant: FeltButtonVariant.quiet,
              expand: true,
              reduceMotion: widget.reduceMotion,
              onPressed: () => _close(false),
            ),
          ],
        ),
      ),
    );
  }
}
