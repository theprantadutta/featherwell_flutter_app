import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../services/ads/ad_service.dart';
import '../../../state/ads.dart';
import '../../../state/economy.dart';
import '../../../state/tuning.dart';
import '../../ads/rewarded.dart';
import '../../common/felt_snack.dart';
import '../../felt/felt_pressable.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';
import '../../theme/tokens.dart';

/// Home: "watch a video, +20 feathers", then a 30 min cooldown.
class FreeFeathersPill extends ConsumerStatefulWidget {
  const FreeFeathersPill({super.key, required this.reduceMotion, this.toastBottom = 24});

  final bool reduceMotion;
  final double toastBottom;

  @override
  ConsumerState<FreeFeathersPill> createState() => _FreeFeathersPillState();
}

class _FreeFeathersPillState extends ConsumerState<FreeFeathersPill> {
  Timer? _tick;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  Duration? _cooldownLeft() {
    final at = ref.read(adSessionProvider).homeFeathersAt;
    if (at == null) return null;
    final left = at.add(Duration(minutes: ref.read(tuningProvider).homeFeathersWaitMinutes)).difference(DateTime.now());
    return left.isNegative ? null : left;
  }

  Future<void> _watch() async {
    if (_busy || _cooldownLeft() != null) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final paid = await watchRewarded(context, ref, AdPlacement.homeFeathers);
    if (!mounted) return;
    setState(() => _busy = false);
    if (paid != RewardedOutcome.rewarded) return;
    final feathers = ref.read(tuningProvider).homeFeathers;
    ref.read(adSessionProvider).homeFeathersAt = DateTime.now();
    ref.read(walletProvider.notifier)
        .earn(feathers, reason: 'ad', source: AdPlacement.homeFeathers);
    showFeltSnack(context, l10n.homeFeathersEarned(feathers),
        bottom: widget.toastBottom);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    final feathers = ref.watch(tuningProvider.select((t) => t.homeFeathers));
    final left = _cooldownLeft();
    final label = left == null
        ? '+$feathers'
        : l10n.homeFeathersWait(left.inMinutes + 1);
    return Semantics(
      button: true,
      label: left == null
          ? '${l10n.homeFeathersTitle}. ${l10n.homeFeathersBody(feathers)}'
          : l10n.homeFeathersWait(left.inMinutes + 1),
      excludeSemantics: true,
      child: FeltPressable(
        onPressed: left == null && !_busy ? _watch : null,
        reduceMotion: widget.reduceMotion,
        builder: (context, depth) => Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(10, 0, 14, 0),
          decoration: BoxDecoration(
            color: left == null ? c.surfaceRaised : c.surfaceSunken,
            borderRadius: BorderRadius.circular(Radii.pill),
            boxShadow: left == null ? Elevations.e1.shadows(c.surfaceEdge, c.shadow) : null,
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            SvgIcon('video', size: 22, color: left == null ? c.secondary : c.inkFaint),
            const SizedBox(width: 6),
            Text(label,
                style: text.label.copyWith(color: left == null ? c.ink : c.inkMuted)),
          ]),
        ),
      ),
    );
  }
}
