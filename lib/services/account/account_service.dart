import '../api/api_client.dart';
import '../auth/secret_store.dart';

/// Outcome of deleting the player's online account.
enum AccountDeletionResult { deleted, noAccount, queued, failed, canceled }

/// The player's online account (Firebase + the Featherwell API).
abstract interface class AccountService {
  bool get hasAccount;

  /// Deletes the account and its server data (`DELETE /api/v1/users/me`).
  Future<AccountDeletionResult> deleteAccount();

  /// Retries a deletion queued while offline; true once it's done (or nothing was pending).
  Future<bool> retryPendingDeletion();
}

/// No account (tests and autopilot).
final class LocalOnlyAccountService implements AccountService {
  const LocalOnlyAccountService();

  @override
  bool get hasAccount => false;

  @override
  Future<AccountDeletionResult> deleteAccount() async => AccountDeletionResult.noAccount;

  @override
  Future<bool> retryPendingDeletion() async => true;
}

const pendingDeletionKey = 'pending_account_deletion';

/// Deletes through the API; offline, the request is remembered and retried on the next
/// online session (the Firebase user stays signed in until then so it can still ask).
final class ApiAccountService implements AccountService {
  ApiAccountService({required this.api, required this.secrets, required this.signedIn});

  final ApiClient api;
  final SecretStore secrets;
  final bool Function() signedIn;

  @override
  bool get hasAccount => signedIn();

  @override
  Future<AccountDeletionResult> deleteAccount() async {
    if (await _delete()) return AccountDeletionResult.deleted;
    await secrets.write(pendingDeletionKey, '1');
    return AccountDeletionResult.queued;
  }

  @override
  Future<bool> retryPendingDeletion() async {
    if (await secrets.read(pendingDeletionKey) == null) return true;
    if (!await _delete()) return false;
    await secrets.delete(pendingDeletionKey);
    return true;
  }

  Future<bool> _delete() async {
    try {
      final r = await api.delete('users/me');
      return r.ok || r.status == 404;
    } on ApiUnavailable {
      return false;
    }
  }
}
