import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../features/accounts/account.dart';

class AccountStore {
  AccountStore(this._prefs);

  static const _accountsKey = 'accounts';

  final SharedPreferences _prefs;

  List<Account> loadAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((entry) => Account.fromJson(entry as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAccounts(List<Account> accounts) async {
    final payload = jsonEncode(accounts.map((a) => a.toJson()).toList());
    await _prefs.setString(_accountsKey, payload);
  }
}
