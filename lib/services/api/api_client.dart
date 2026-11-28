import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

/// The API base URL: `--dart-define=API_URL` wins, then `.env` (PROD in release, DEV otherwise).
String apiBaseUrl() {
  const override = String.fromEnvironment('API_URL');
  if (override.isNotEmpty) return override;
  final key = kReleaseMode ? 'PROD_API_BACKEND_URL' : 'DEV_API_BACKEND_URL';
  final value = dotenv.isInitialized ? dotenv.maybeGet(key) : null;
  return (value == null || value.isEmpty) ? 'https://featherwell.pranta.dev' : value;
}

/// An HTTP answer; [body] is decoded JSON (or null when empty).
final class ApiResponse {
  const ApiResponse(this.status, this.body);
  final int status;
  final Object? body;

  bool get ok => status >= 200 && status < 300;
  Map<String, dynamic> get json => (body as Map<String, dynamic>?) ?? const {};

  /// Will never succeed as sent (drop it): 400, 404, 409, 422.
  bool get permanent => status == 400 || status == 404 || status == 409 || status == 422;
}

/// The API couldn't be reached (offline, timeout, DNS); keep the work queued.
final class ApiUnavailable implements Exception {
  const ApiUnavailable(this.cause);
  final Object cause;
  @override
  String toString() => 'ApiUnavailable($cause)';
}

/// Our JWT; `refresh` asks for a fresh one after a 401.
typedef TokenSource = Future<String?> Function({bool refresh});

/// The Featherwell API (docs/api-contract.md). Every call is optional enrichment.
abstract interface class ApiClient {
  Future<ApiResponse> get(String path, {bool auth = true});
  Future<ApiResponse> post(String path, Object? body, {bool auth = true});
  Future<ApiResponse> put(String path, Object? body, {bool auth = true});
  Future<ApiResponse> delete(String path, {Object? body, bool auth = true});
}

/// Client headers the server reads on every request.
final class ClientInfo {
  const ClientInfo({required this.installId, required this.version, required this.build});
  final Future<String> Function() installId;
  final String version;
  final String build;

  String get platform => Platform.isIOS ? 'ios' : 'android';
}

final class HttpApiClient implements ApiClient {
  HttpApiClient({
    required this.baseUrl,
    required this.client,
    required this.token,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _http = httpClient ?? http.Client();

  final String baseUrl;
  final Future<ClientInfo> Function() client;
  final TokenSource token;
  final Duration timeout;
  final http.Client _http;

  Uri _uri(String path) => Uri.parse(path.startsWith('/') ? '$baseUrl$path' : '$baseUrl/api/v1/$path');

  @override
  Future<ApiResponse> get(String path, {bool auth = true}) => _send('GET', path, null, auth);
  @override
  Future<ApiResponse> post(String path, Object? body, {bool auth = true}) => _send('POST', path, body, auth);
  @override
  Future<ApiResponse> put(String path, Object? body, {bool auth = true}) => _send('PUT', path, body, auth);
  @override
  Future<ApiResponse> delete(String path, {Object? body, bool auth = true}) =>
      _send('DELETE', path, body, auth);

  Future<ApiResponse> _send(String method, String path, Object? body, bool auth) async {
    var response = await _once(method, path, body, auth, refresh: false);
    // An expired JWT: sign in again once, then retry.
    if (auth && response.status == 401) response = await _once(method, path, body, auth, refresh: true);
    return response;
  }

  Future<ApiResponse> _once(String method, String path, Object? body, bool auth, {required bool refresh}) async {
    try {
      final info = await client();
      final headers = {
        'Accept': 'application/json',
        'X-Install-Id': await info.installId(),
        'X-App-Version': info.version,
        'X-App-Build': info.build,
        'X-Platform': info.platform,
        if (body != null) 'Content-Type': 'application/json',
      };
      if (auth) {
        final jwt = await token(refresh: refresh);
        if (jwt == null) return const ApiResponse(401, null);
        headers['Authorization'] = 'Bearer $jwt';
      }
      final request = http.Request(method, _uri(path))..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final streamed = await _http.send(request).timeout(timeout);
      final response = await http.Response.fromStream(streamed).timeout(timeout);
      Object? decoded;
      if (response.body.isNotEmpty) {
        try {
          decoded = jsonDecode(response.body);
        } on FormatException {
          decoded = null;
        }
      }
      return ApiResponse(response.statusCode, decoded);
    } on SocketException catch (e) {
      throw ApiUnavailable(e);
    } on TimeoutException catch (e) {
      throw ApiUnavailable(e);
    } on http.ClientException catch (e) {
      throw ApiUnavailable(e);
    } on HandshakeException catch (e) {
      throw ApiUnavailable(e);
    }
  }
}
