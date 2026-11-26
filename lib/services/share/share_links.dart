import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Public share links. The base URL is app config (`SHARE_BASE_URL` in .env)
/// and must stay alive permanently: old installs keep the URL they shipped with.
const defaultShareBaseUrl = 'https://featherwell.pranta.dev';

String get shareBaseUrl {
  final configured =
      dotenv.isInitialized ? dotenv.env['SHARE_BASE_URL']?.trim() : null;
  final base = configured == null || configured.isEmpty
      ? defaultShareBaseUrl
      : configured;
  return base.endsWith('/') ? base.substring(0, base.length - 1) : base;
}

/// The store-redirect link with an attribution source (e.g. `birdcard`).
String shareLink(String source) =>
    '$shareBaseUrl/get?src=${Uri.encodeQueryComponent(source)}';
