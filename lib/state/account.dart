import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/account/account_service.dart';
import '../services/analytics/game_events.dart';
import 'analytics.dart';
import 'daily.dart';
import 'economy.dart';
import 'progress.dart';
import 'purchases.dart';
import 'reminders/reminders_controller.dart';
import 'settings.dart';
import 'store.dart';

final accountServiceProvider =
    Provider<AccountService>((ref) => const LocalOnlyAccountService());

/// "Delete my data": the online account first (when there is one), then every
/// local row, then fresh state as on a new install.
final class DataEraser {
  DataEraser(this._ref);
  final Ref _ref;

  Future<AccountDeletionResult> eraseEverything() async {
    await _ref.read(analyticsProvider).deleteData();
    final account = _ref.read(accountServiceProvider);
    var result = AccountDeletionResult.noAccount;
    if (account.hasAccount) {
      result = await account.deleteAccount();
      // Offline or failed: Phase 10 queues the deletion to retry once online; local data goes regardless.
      if (result == AccountDeletionResult.failed) result = AccountDeletionResult.queued;
    }
    await _ref.read(remindersProvider).cancelAll();
    await _ref.read(appStoreProvider).eraseAll();
    _ref
      ..invalidate(settingsProvider)
      ..invalidate(progressProvider)
      ..invalidate(walletProvider)
      ..invalidate(giftsProvider)
      ..invalidate(birdbookProvider)
      ..invalidate(wardrobeProvider)
      ..invalidate(hintAllowanceProvider)
      ..invalidate(dailyProvider)
      // Store purchases come back with Restore (or the next launch's store check).
      ..invalidate(entitlementsProvider);
    return result;
  }
}

final dataEraserProvider = Provider<DataEraser>(DataEraser.new);
