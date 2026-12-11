import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/review.dart';
import '../../state/updates.dart';
import '../felt/felt_button.dart';
import '../felt/felt_modal.dart';
import '../felt/svg_icon.dart';
import '../theme/app_theme.dart';

/// Lets the celebration settle before anything asks for attention.
const homePromptDelay = Duration(milliseconds: 1800);

/// One prompt per Home visit, never over gameplay: Play's update offer first
/// (Android, once a session), then the review card after a happy moment.
/// [stillHome] guards against the player having left Home during the wait.
Future<void> runHomePrompts(
  BuildContext Function() context,
  WidgetRef ref, {
  required bool Function() stillHome,
  required bool reduceMotion,
}) async {
  final updates = ref.read(playUpdateControllerProvider);
  final flow = await updates.checkOnce();
  await Future<void>.delayed(homePromptDelay);
  if (!stillHome()) return;
  if (flow == PlayUpdateFlow.offer && !_offerShown) {
    _offerShown = true;
    updates.offered();
    final accepted = await showFeltModal<bool>(
      context(),
      reduceMotion: reduceMotion,
      barrierDismissible: true,
      builder: (_) => UpdateOfferSheet(reduceMotion: reduceMotion),
    );
    if (accepted ?? false) {
      await updates.accept();
    } else {
      await updates.snooze();
    }
    return;
  }
  await ref.read(reviewControllerProvider).maybeAsk();
}

var _offerShown = false;

/// "A new version is ready": Update now runs Play's own update; Later waits a day.
class UpdateOfferSheet extends StatelessWidget {
  const UpdateOfferSheet({super.key, required this.reduceMotion});

  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = FeltColors.of(context);
    final text = FeltTextStyles.of(context);
    return FeltModalSheet(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: SvgIcon('restore', size: 36, color: c.secondary)),
          const SizedBox(height: 10),
          Text(l10n.updateOfferTitle, textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
          const SizedBox(height: 10),
          Text(l10n.updateOfferBody, textAlign: TextAlign.center, style: text.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: 20),
          FeltButton(
            label: l10n.updateNow,
            expand: true,
            reduceMotion: reduceMotion,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          const SizedBox(height: 10),
          FeltButton(
            label: l10n.updateLater,
            variant: FeltButtonVariant.quiet,
            expand: true,
            reduceMotion: reduceMotion,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
