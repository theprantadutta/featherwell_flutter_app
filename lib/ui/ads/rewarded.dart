import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/ads/ad_service.dart';
import '../../state/ads.dart';
import '../common/felt_snack.dart';

/// Plays a rewarded video for [placement]; on no fill tells the player unless
/// the caller has its own fallback ([quietNoFill]).
Future<RewardedOutcome> watchRewarded(BuildContext context, WidgetRef ref, String placement,
    {bool quietNoFill = false}) async {
  final message = AppLocalizations.of(context).adNoVideo;
  final outcome = await ref.read(adActionsProvider).watchRewarded(placement);
  if (outcome == RewardedOutcome.unavailable && !quietNoFill && context.mounted) {
    showFeltSnack(context, message);
  }
  return outcome;
}
