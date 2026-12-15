import 'package:share_plus/share_plus.dart';

import '../../l10n/generated/app_localizations.dart';
import '../../services/share/share_links.dart';

/// Opens the system share sheet with a short invite and the store link.
Future<void> shareApp(AppLocalizations l10n) =>
    SharePlus.instance.share(ShareParams(text: l10n.shareAppText(shareLink('settings'))));
