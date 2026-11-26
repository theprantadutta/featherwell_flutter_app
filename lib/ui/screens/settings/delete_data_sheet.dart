import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../felt/felt_button.dart';
import '../../felt/felt_modal.dart';
import '../../felt/svg_icon.dart';
import '../../theme/app_theme.dart';

/// "Delete all your data?": plain copy, a destructive confirm and a safe cancel.
class DeleteDataSheet extends StatelessWidget {
  const DeleteDataSheet({super.key, required this.reduceMotion});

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
          Center(child: SvgIcon('trash', size: 36, color: c.danger)),
          const SizedBox(height: 10),
          Text(l10n.deleteDataTitle,
              textAlign: TextAlign.center, style: text.title.copyWith(color: c.ink)),
          const SizedBox(height: 10),
          Text(l10n.deleteDataBody,
              textAlign: TextAlign.center, style: text.body.copyWith(color: c.inkMuted)),
          const SizedBox(height: 20),
          FeltButton(
            label: l10n.deleteDataCancel,
            expand: true,
            reduceMotion: reduceMotion,
            onPressed: () => Navigator.of(context).pop(false),
          ),
          const SizedBox(height: 6),
          Center(
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.deleteDataConfirm,
                  style: text.label.copyWith(color: c.danger, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
