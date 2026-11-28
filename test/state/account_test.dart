import 'package:featherwell_flutter_app/services/account/account_service.dart';
import 'package:featherwell_flutter_app/state/account.dart';
import 'package:featherwell_flutter_app/state/economy.dart';
import 'package:featherwell_flutter_app/state/store.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _FakeAccount implements AccountService {
  _FakeAccount(this.result);
  final AccountDeletionResult result;
  var calls = 0;

  @override
  bool get hasAccount => true;

  @override
  Future<AccountDeletionResult> deleteAccount() async {
    calls++;
    return result;
  }

  @override
  Future<bool> retryPendingDeletion() async => true;
}

ProviderContainer _container(AccountService account) {
  final c = ProviderContainer(overrides: [
    appStoreProvider.overrideWithValue(MemoryAppStore(const AppSnapshot(feathers: 300))),
    accountServiceProvider.overrideWithValue(account),
  ]);
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('no account: local data is erased', () async {
    final c = _container(const LocalOnlyAccountService());
    expect(c.read(walletProvider), 300);
    expect(await c.read(dataEraserProvider).eraseEverything(), AccountDeletionResult.noAccount);
    expect(c.read(walletProvider), 0);
  });

  test('the online account is deleted first', () async {
    final account = _FakeAccount(AccountDeletionResult.deleted);
    final c = _container(account);
    expect(await c.read(dataEraserProvider).eraseEverything(), AccountDeletionResult.deleted);
    expect(account.calls, 1);
    expect(c.read(walletProvider), 0);
  });

  test('offline: the deletion is queued and local data still goes', () async {
    final c = _container(_FakeAccount(AccountDeletionResult.queued));
    expect(await c.read(dataEraserProvider).eraseEverything(), AccountDeletionResult.queued);
    expect(c.read(appStoreProvider).snapshot.feathers, 0);
  });
}
