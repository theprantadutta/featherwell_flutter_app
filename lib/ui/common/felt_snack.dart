import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../theme/tokens.dart';

/// A short felt message at the bottom of the screen.
void showFeltSnack(BuildContext context, String message) {
  final c = FeltColors.of(context);
  final text = FeltTextStyles.of(context);
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.surfaceRaised,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.md)),
      content: Text(message, style: text.body.copyWith(color: c.ink)),
      duration: const Duration(seconds: 2),
    ));
}
