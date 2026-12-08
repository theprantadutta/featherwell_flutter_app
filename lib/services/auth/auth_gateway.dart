import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The Firebase identity on this device.
final class AuthUser {
  const AuthUser({required this.uid, required this.isAnonymous, this.email, this.displayName});
  final String uid;
  final bool isAnonymous;
  final String? email;
  final String? displayName;
}

/// How a sign-in ended.
enum SignInOutcome {
  /// The anonymous account was upgraded in place (same uid, progress kept).
  linked,

  /// Now signed in to a different, existing account.
  switched,

  canceled,
  wrongCredentials,
  offline,
  failed,
}

/// Firebase Auth plus Google sign-in, behind an interface tests can fake.
abstract interface class AuthGateway {
  AuthUser? get current;
  Future<AuthUser> signInAnonymously();
  Future<String?> idToken({bool forceRefresh = false});
  Future<SignInOutcome> signInWithGoogle();
  Future<SignInOutcome> signInWithApple();

  /// Revokes Sign in with Apple tokens before the account is deleted; false if the player backs out.
  Future<bool> prepareAccountDeletion();
  Future<SignInOutcome> signInWithEmail(String email, String password);
  Future<void> signOut();
}

final class FirebaseAuthGateway implements AuthGateway {
  FirebaseAuthGateway({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;
  Future<void>? _googleReady;

  static AuthUser? _map(User? u) => u == null
      ? null
      : AuthUser(uid: u.uid, isAnonymous: u.isAnonymous, email: u.email, displayName: u.displayName);

  @override
  AuthUser? get current => _map(_auth.currentUser);

  @override
  Future<AuthUser> signInAnonymously() async => _map((await _auth.signInAnonymously()).user)!;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async =>
      _auth.currentUser?.getIdToken(forceRefresh);

  Future<void> _initGoogle() => _googleReady ??= GoogleSignIn.instance.initialize(
        serverClientId: dotenv.isInitialized ? dotenv.maybeGet('GOOGLE_WEB_CLIENT_ID') : null,
      );

  @override
  Future<SignInOutcome> signInWithGoogle() async {
    try {
      await _initGoogle();
      final account = await GoogleSignIn.instance.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) return SignInOutcome.failed;
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final user = _auth.currentUser;
      if (user != null && user.isAnonymous) {
        try {
          final linked = await user.linkWithCredential(credential);
          await _adoptProfileName(linked.user, account.displayName);
          return SignInOutcome.linked;
        } on FirebaseAuthException catch (e) {
          // That Google account already has a Featherwell account: sign in to it instead.
          if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
          await _auth.signInWithCredential(e.credential ?? credential);
          return SignInOutcome.switched;
        }
      }
      await _auth.signInWithCredential(credential);
      return SignInOutcome.switched;
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled ? SignInOutcome.canceled : SignInOutcome.failed;
    } on FirebaseAuthException catch (e) {
      return e.code == 'network-request-failed' ? SignInOutcome.offline : SignInOutcome.failed;
    }
  }

  AppleAuthProvider get _apple => AppleAuthProvider()
    ..addScope('email')
    ..addScope('name');

  @override
  Future<SignInOutcome> signInWithApple() async {
    try {
      final user = _auth.currentUser;
      if (user != null && user.isAnonymous) {
        try {
          final linked = await user.linkWithProvider(_apple);
          await _adoptProfileName(linked.user, linked.additionalUserInfo?.profile?['name'] as String?);
          return SignInOutcome.linked;
        } on FirebaseAuthException catch (e) {
          // That Apple ID already has a Featherwell account: sign in to it instead.
          if (e.code != 'credential-already-in-use' && e.code != 'email-already-in-use') rethrow;
          if (e.credential != null) {
            await _auth.signInWithCredential(e.credential!);
          } else {
            await _auth.signInWithProvider(_apple);
          }
          return SignInOutcome.switched;
        }
      }
      await _auth.signInWithProvider(_apple);
      return SignInOutcome.switched;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        // Matched by prefix to keep the plugin's UK-spelled code out of our code.
        final c when c == 'canceled' || c == 'web-context-canceled' || c.startsWith('user-cancel') =>
          SignInOutcome.canceled,
        'network-request-failed' => SignInOutcome.offline,
        _ when (e.message ?? '').contains('1001') => SignInOutcome.canceled,
        _ => SignInOutcome.failed,
      };
    }
  }

  @override
  Future<bool> prepareAccountDeletion() async {
    final user = _auth.currentUser;
    if (user == null || !user.providerData.any((p) => p.providerId == 'apple.com')) return true;
    final UserCredential credential;
    try {
      credential = await user.reauthenticateWithProvider(_apple);
    } on FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') return true;
      return false;
    }
    final code = credential.additionalUserInfo?.authorizationCode;
    if (code == null) return true;
    try {
      await _auth.revokeTokenWithAuthorizationCode(code);
    } on FirebaseAuthException catch (e) {
      // Best effort: the server still deletes the account and the Firebase user.
      debugPrint('Apple token revocation failed: ${e.code}');
    }
    return true;
  }

  // Linking keeps the guest's uid but not the Google profile name; copy it so ID tokens carry `name`.
  Future<void> _adoptProfileName(User? user, String? name) async {
    if (user == null || name == null || name.trim().isEmpty || (user.displayName?.isNotEmpty ?? false)) return;
    try {
      await user.updateDisplayName(name.trim());
      await user.getIdToken(true);
    } on FirebaseAuthException {
      // The server falls back to the provider profile, so a failure here only costs a lookup.
    }
  }

  @override
  Future<SignInOutcome> signInWithEmail(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
      return SignInOutcome.switched;
    } on FirebaseAuthException catch (e) {
      return switch (e.code) {
        'network-request-failed' => SignInOutcome.offline,
        'invalid-credential' || 'wrong-password' || 'user-not-found' || 'invalid-email' ||
        'user-disabled' =>
          SignInOutcome.wrongCredentials,
        _ => SignInOutcome.failed,
      };
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _initGoogle();
      await GoogleSignIn.instance.signOut();
    } on Object {
      // Not signed in with Google.
    }
    await _auth.signOut();
  }
}
