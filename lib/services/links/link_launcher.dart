import 'package:url_launcher/url_launcher.dart';

/// Opens public web links (privacy policy, terms) outside the app.
abstract interface class LinkLauncher {
  Future<bool> open(String url);
}

final class UrlLinkLauncher implements LinkLauncher {
  const UrlLinkLauncher();

  @override
  Future<bool> open(String url) async {
    try {
      return await launchUrl(Uri.parse(url),
          mode: LaunchMode.externalApplication);
    } on Object {
      return false;
    }
  }
}
