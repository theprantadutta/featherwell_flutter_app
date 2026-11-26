import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../felt/felt_button.dart';
import '../theme/app_theme.dart';

/// Back button + display title + optional trailing widget, per the mockups.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({super.key, required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          FeltIconButton(
            icon: 'back',
            round: true,
            semanticLabel: l10n.homeBack,
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FeltTextStyles.of(context).display.copyWith(fontSize: 28),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
