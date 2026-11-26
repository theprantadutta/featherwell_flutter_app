import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/links.dart';
import 'felt_snack.dart';

/// Opens [url] in the browser; shows a toast if nothing could open it.
Future<void> openLink(BuildContext context, WidgetRef ref, String url) async {
  final message = AppLocalizations.of(context).linkOpenFailed;
  final opened = await ref.read(linkLauncherProvider).open(url);
  if (!opened && context.mounted) showFeltSnack(context, message);
}
