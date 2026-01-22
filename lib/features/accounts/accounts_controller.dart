import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/storage/account_store.dart';
import 'account.dart';

final sharedPrefsProvider = FutureProvider<SharedPreferences>((ref) async {
  return SharedPreferences.getInstance();
});

final accountsControllerProvider =
    StateNotifierProvider<AccountsController, List<Account>>((ref) {
  final prefs = ref.watch(sharedPrefsProvider).requireValue;
  final store = AccountStore(prefs);
  return AccountsController(store);
});

class AccountsController extends StateNotifier<List<Account>> {
  AccountsController(this._store) : super([]) {
    _load();
  }

  final AccountStore _store;
  final _uuid = const Uuid();

  void _load() {
    state = _store.loadAccounts();
  }

  Future<void> addAccount(String displayName) async {
    final account = Account(
      id: _uuid.v4(),
      displayName: displayName,
      isDefault: state.isEmpty,
    );
    final updated = [...state, account];
    state = updated;
    await _store.saveAccounts(updated);
  }

  Future<void> renameAccount(String id, String newName) async {
    final updated = state
        .map((account) =>
            account.id == id ? account.copyWith(displayName: newName) : account)
        .toList();
    state = updated;
    await _store.saveAccounts(updated);
  }

  Future<void> removeAccount(String id) async {
    final removed = state.where((account) => account.id != id).toList();
    final hasDefault = removed.any((account) => account.isDefault);
    final updated = hasDefault
        ? removed
        : removed
            .asMap()
            .entries
            .map((entry) => entry.key == 0
                ? entry.value.copyWith(isDefault: true)
                : entry.value)
            .toList();
    state = updated;
    await _store.saveAccounts(updated);
  }

  Future<void> setDefault(String id) async {
    final updated = state
        .map((account) => account.copyWith(isDefault: account.id == id))
        .toList();
    state = updated;
    await _store.saveAccounts(updated);
  }
}
