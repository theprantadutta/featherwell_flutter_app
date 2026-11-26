import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../state/links.dart';
import 'felt_snack.dart';
import 'links.dart';
import 'parental_gate.dart';

/// Opens [url] outside the game after the parental gate; toasts if nothing opened it.
Future<void> openLink(BuildContext context, WidgetRef ref, String url) async {
  final message = AppLocalizations.of(context).linkOpenFailed;
  if (!await showParentalGate(context)) return;
  final opened = await ref.read(linkLauncherProvider).open(url);
  if (!opened && context.mounted) showFeltSnack(context, message);
}

/// The contact email as a mailto link, with app version and platform pre-filled.
String contactMailto({
  required String subject,
  required String body,
}) =>
    'mailto:$contactEmail?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}';

/// Opens the player's mail app (after the parental gate) to write to us.
Future<void> openContactEmail(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  if (!await showParentalGate(context)) return;
  var version = '?', build = '?';
  try {
    final info = await PackageInfo.fromPlatform();
    version = info.version;
    build = info.buildNumber;
  } on Object {
    // Version is a nice-to-have in the email.
  }
  final platform = '${Platform.operatingSystem} ${Platform.operatingSystemVersion}';
  final url = contactMailto(
    subject: l10n.contactEmailSubject,
    body: l10n.contactEmailBody(version, build, platform),
  );
  final opened = await ref.read(linkLauncherProvider).open(url);
  if (!opened && context.mounted) {
    showFeltSnack(context, l10n.contactNoMailApp(contactEmail));
  }
}
