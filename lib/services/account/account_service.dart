/// Outcome of deleting the player's online account.
enum AccountDeletionResult { deleted, noAccount, queued, failed }

/// The player's anonymous online account (Firebase anonymous auth + backend).
abstract interface class AccountService {
  bool get hasAccount;

  /// Deletes the account and its server data (`DELETE /api/v1/users/me`).
  Future<AccountDeletionResult> deleteAccount();
}

/// v1 plays fully offline with no account; Phase 10 replaces this.
final class LocalOnlyAccountService implements AccountService {
  const LocalOnlyAccountService();

  @override
  bool get hasAccount => false;

  @override
  Future<AccountDeletionResult> deleteAccount() async =>
      AccountDeletionResult.noAccount;
}
