import 'package:material_ui/material_ui.dart';

/// Uppercase for eyebrow labels. Dart's own version turns the Turkish i into I, not İ.
String upperFor(BuildContext context, String text) =>
    Localizations.maybeLocaleOf(context)?.languageCode == 'tr'
        ? text.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase()
        : text.toUpperCase();
