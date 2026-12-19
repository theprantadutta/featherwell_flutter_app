import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/api/api_client.dart';
import '../services/auth/auth_gateway.dart';
import '../services/auth/secret_store.dart';
import 'autopilot.dart';

/// Overridden in main() with Firebase; tests use fakes.
final authGatewayProvider = Provider<AuthGateway?>((ref) => null);
final secretStoreProvider = Provider<SecretStore>((ref) => MemorySecretStore());

const _installIdKey = 'install_id';
const _jwtKey = 'api_jwt';

/// The per-install id the API rate-limits by (random, never tied to a person).
final installIdProvider = FutureProvider<String>((ref) async {
  final secrets = ref.read(secretStoreProvider);
  final existing = await secrets.read(_installIdKey);
  if (existing != null) return existing;
  final rnd = Random.secure();
  final id = List.generate(16, (_) => rnd.nextInt(256).toRadixString(16).padLeft(2, '0')).join();
  await secrets.write(_installIdKey, id);
  return id;
});

final _clientInfoProvider = FutureProvider<ClientInfo>((ref) async {
  var version = '0.0.0', build = '0';
  try {
    final info = await PackageInfo.fromPlatform();
    version = info.version;
    build = info.buildNumber;
  } on Object {
    // Headers fall back to zeros in tests.
  }
  return ClientInfo(installId: () => ref.read(installIdProvider.future), version: version, build: build);
});

/// The API client; its token comes from the session (re-auth on 401).
final apiClientProvider = Provider<ApiClient>((ref) => HttpApiClient(
      baseUrl: apiBaseUrl(),
      client: () => ref.read(_clientInfoProvider.future),
      token: ({bool refresh = false}) => ref.read(sessionProvider.notifier).accessToken(refresh: refresh),
    ));

/// The player as the API knows them.
final class ApiUser {
  const ApiUser({
    required this.id,
    required this.username,
    required this.isAnonymous,
    required this.provider,
    this.email,
    this.displayName,
  });

  final String id;
  final String username;
  final bool isAnonymous;
  final String provider;
  final String? email;
  final String? displayName;

  static ApiUser fromJson(Map<String, dynamic> j) => ApiUser(
        id: (j['user_id'] ?? j['id']) as String,
        username: j['username'] as String? ?? '',
        isAnonymous: j['is_anonymous'] as bool? ?? true,
        provider: j['auth_provider'] as String? ?? 'anonymous',
        email: j['email'] as String?,
        displayName: j['display_name'] as String?,
      );

  ApiUser withUsername(String name) => ApiUser(
      id: id, username: name, isAnonymous: isAnonymous, provider: provider, email: email, displayName: displayName);
}

enum SessionStatus { starting, online, offline }

final class SessionState {
  const SessionState({this.status = SessionStatus.starting, this.user, this.busy = false});
  final SessionStatus status;
  final ApiUser? user;

  /// A sign-in or sign-out is in progress.
  final bool busy;

  bool get online => status == SessionStatus.online && user != null;

  /// Signed in with Google or email (not just the background anonymous account).
  bool get signedIn => user != null && !user!.isAnonymous;

  SessionState copyWith({SessionStatus? status, ApiUser? user, bool? busy}) =>
      SessionState(status: status ?? this.status, user: user ?? this.user, busy: busy ?? this.busy);
}

/// Runs after every account change: (old uid, new uid). The sync engine seeds local
/// progress into a switched account.
typedef AccountChanged = Future<void> Function(String? fromUid, String toUid);

/// Background sign-in that never blocks play: anonymous Firebase first, then our JWT.
/// Retries quietly with backoff; Google and email sign-in upgrade or switch accounts.
class SessionController extends Notifier<SessionState> {
  @override
  SessionState build() {
    ref.onDispose(() => _retry?.cancel());
    return const SessionState();
  }

  String? _jwt;
  Future<String?>? _exchanging;
  Timer? _retry;
  var _failures = 0;

  /// Listeners the sync and push layers register (kept off the provider graph).
  final List<AccountChanged> onAccountChanged = [];
  final List<VoidCallback> onOnline = [];

  AuthGateway? get _auth => ref.read(authGatewayProvider);

  /// Starts the background session; safe to call again (resume, retry).
  Future<void> start() async {
    if (kAutopilot || _auth == null || state.online || _exchanging != null) return;
    await _connect();
  }

  Future<bool> _connect() async {
    final auth = _auth!;
    try {
      if (auth.current == null) await auth.signInAnonymously();
    } on Object catch (e) {
      debugPrint('Anonymous sign-in failed: $e');
      _scheduleRetry();
      return false;
    }
    final jwt = await accessToken(refresh: true);
    return jwt != null;
  }

  /// Our JWT, exchanging the Firebase ID token for a fresh one when needed.
  Future<String?> accessToken({bool refresh = false}) async {
    if (!refresh && _jwt != null) return _jwt;
    return _exchanging ??= _exchange().whenComplete(() => _exchanging = null);
  }

  Future<String?> _exchange() async {
    final auth = _auth;
    if (auth == null || auth.current == null) return null;
    try {
      final idToken = await auth.idToken(forceRefresh: true);
      if (idToken == null) return null;
      final r = await ref.read(apiClientProvider).post('auth/firebase', {
        'firebase_token': idToken,
        'time_zone_offset_minutes': DateTime.now().timeZoneOffset.inMinutes,
      }, auth: false);
      if (!r.ok) {
        debugPrint('auth/firebase answered ${r.status}');
        if (!r.permanent) _scheduleRetry();
        state = state.copyWith(status: SessionStatus.offline);
        return null;
      }
      _jwt = r.json['access_token'] as String?;
      if (_jwt != null) await ref.read(secretStoreProvider).write(_jwtKey, _jwt!);
      _failures = 0;
      _retry?.cancel();
      final wasOnline = state.online;
      state = state.copyWith(status: SessionStatus.online, user: ApiUser.fromJson(r.json));
      if (!wasOnline) {
        for (final f in onOnline) {
          f();
        }
      }
      return _jwt;
    } on ApiUnavailable {
      state = state.copyWith(status: SessionStatus.offline);
      _scheduleRetry();
      return null;
    } on Object catch (e) {
      debugPrint('Session exchange failed: $e');
      state = state.copyWith(status: SessionStatus.offline);
      _scheduleRetry();
      return null;
    }
  }

  void _scheduleRetry() {
    if (_retry?.isActive ?? false) return;
    const delays = [15, 60, 300, 900];
    final seconds = delays[_failures.clamp(0, delays.length - 1)];
    _failures++;
    _retry = Timer(Duration(seconds: seconds), () => unawaited(start()));
  }

  Future<SignInOutcome> signInWithGoogle() => _switch((auth) => auth.signInWithGoogle());

  Future<SignInOutcome> signInWithApple() => _switch((auth) => auth.signInWithApple());

  Future<SignInOutcome> signInWithEmail(String email, String password) =>
      _switch((auth) => auth.signInWithEmail(email, password));

  Future<SignInOutcome> _switch(Future<SignInOutcome> Function(AuthGateway) signIn) async {
    final auth = _auth;
    if (auth == null) return SignInOutcome.failed;
    state = state.copyWith(busy: true);
    try {
      final from = auth.current?.uid;
      final outcome = await signIn(auth);
      if (outcome != SignInOutcome.linked && outcome != SignInOutcome.switched) return outcome;
      _jwt = null;
      final jwt = await accessToken(refresh: true);
      final to = auth.current?.uid;
      if (to != null && to != from) {
        for (final f in onAccountChanged) {
          await f(from, to);
        }
      }
      return jwt == null ? SignInOutcome.offline : outcome;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// Signs out of Google/email; play continues on a fresh anonymous account.
  Future<void> signOut({Future<void> Function()? beforeSignOut}) async {
    final auth = _auth;
    if (auth == null) return;
    state = state.copyWith(busy: true);
    try {
      final from = auth.current?.uid;
      if (beforeSignOut != null) await beforeSignOut();
      await auth.signOut();
      _jwt = null;
      await ref.read(secretStoreProvider).delete(_jwtKey);
      state = SessionState(status: SessionStatus.starting, busy: true);
      if (await _connect()) {
        final to = auth.current?.uid;
        if (to != null) {
          for (final f in onAccountChanged) {
            await f(from, to);
          }
        }
      }
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// `PUT users/me/username`: null on success, else the reason (taken, invalid, offline).
  Future<String?> setUsername(String name) async {
    try {
      final r = await ref.read(apiClientProvider).put('users/me/username', {'username': name.trim()});
      if (r.ok) {
        final user = state.user;
        if (user != null) state = state.copyWith(user: user.withUsername(r.json['username'] as String? ?? name));
        return null;
      }
      return switch (r.status) { 409 => 'taken', 422 => 'invalid', _ => 'failed' };
    } on ApiUnavailable {
      return 'offline';
    }
  }

  /// After the server deleted the account: forget it and start over anonymously.
  Future<void> forgetAccount() async {
    _jwt = null;
    final secrets = ref.read(secretStoreProvider);
    await secrets.delete(_jwtKey);
    // A fresh install id too, so nothing sent from now on links back to the deleted data.
    await secrets.delete(_installIdKey);
    ref.invalidate(installIdProvider);
    try {
      await _auth?.signOut();
    } on Object {
      // Already gone server-side.
    }
    state = const SessionState();
    unawaited(start());
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionState>(SessionController.new);
