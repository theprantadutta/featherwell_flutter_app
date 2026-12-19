import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../state/economy.dart';
import '../../../state/settings.dart';
import '../../felt/felt_button.dart';
import '../../felt/pills.dart';
import '../../routing/router.dart';
import '../../theme/app_theme.dart';

/// Back button + display title + optional trailing (usually the feather pill).
class ScreenHeader extends ConsumerWidget {
  const ScreenHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = FeltTextStyles.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          FeltIconButton(
            icon: 'back',
            round: true,
            semanticLabel: l10n.birdbookBack,
            reduceMotion: reduceMotionOf(context, ref),
            onPressed: () => context.canPop()
                ? context.pop()
                : context.go(Routes.home),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(title, maxLines: 1, style: text.display),
            ),
          ),
          if (trailing != null) const SizedBox(width: 10),
          ?trailing,
        ],
      ),
    );
  }
}

/// The feather balance pill used in screen headers.
class FeatherBalance extends ConsumerWidget {
  const FeatherBalance({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feathers = ref.watch(walletProvider);
    return CounterPill(
      value: NumberFormat.decimalPattern().format(feathers),
      semanticLabel: AppLocalizations.of(context).birdbookFeathers(feathers),
      reduceMotion: reduceMotionOf(context, ref),
    );
  }
}

bool reduceMotionOf(BuildContext context, WidgetRef ref) =>
    MediaQuery.of(context).disableAnimations ||
    ref.watch(settingsProvider.select((s) => s.reduceMotion));
