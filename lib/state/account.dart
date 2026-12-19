import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/account/account_service.dart';
import '../services/analytics/game_events.dart';
import 'activity.dart';
import 'analytics.dart';
import 'refresh.dart';
import 'reminders/reminders_controller.dart';
import 'session.dart';
import 'store.dart';

/// The API account when signed in to Firebase; none in tests and autopilot.
final accountServiceProvider = Provider<AccountService>((ref) {
  if (ref.read(authGatewayProvider) == null) return const LocalOnlyAccountService();
  return ApiAccountService(
    api: ref.read(apiClientProvider),
    secrets: ref.read(secretStoreProvider),
    signedIn: () => ref.read(authGatewayProvider)?.current != null,
  );
});

/// "Delete my data": the online account first (when there is one), then every
/// local row, then fresh state as on a new install. Offline, the server-side
/// deletion is remembered and retried on the next online session.
final class DataEraser {
  DataEraser(this._ref);
  final Ref _ref;

  Future<AccountDeletionResult> eraseEverything() async {
    final account = _ref.read(accountServiceProvider);
    // Sign in with Apple accounts revoke their Apple tokens first (App Store 5.1.1(v)).
    final auth = _ref.read(authGatewayProvider);
    if (account.hasAccount && auth != null && !await auth.prepareAccountDeletion()) {
      return AccountDeletionResult.canceled;
    }
    await _ref.read(analyticsProvider).deleteData();
    var result = AccountDeletionResult.noAccount;
    if (account.hasAccount) result = await account.deleteAccount();
    await _ref.read(remindersProvider).cancelAll();
    await _ref.read(appStoreProvider).eraseAll();
    await _ref.read(activityProvider).forget();
    reloadStateFromStore(_ref);
    // Deleted: start over on a fresh anonymous account. Queued: stay signed in so the retry can ask.
    if (result == AccountDeletionResult.deleted) {
      await _ref.read(sessionProvider.notifier).forgetAccount();
    }
    return result;
  }
}

final dataEraserProvider = Provider<DataEraser>(DataEraser.new);
