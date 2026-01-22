import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'account.dart';
import 'accounts_controller.dart';

final activeAccountIdProvider = StateProvider<String?>((ref) {
  final accounts = ref.watch(accountsControllerProvider);
  if (accounts.isEmpty) {
    return null;
  }
  final defaultAccount = accounts.firstWhere(
    (account) => account.isDefault,
    orElse: () => accounts.first,
  );
  return defaultAccount.id;
});

final activeAccountProvider = Provider<Account?>((ref) {
  final accounts = ref.watch(accountsControllerProvider);
  final activeId = ref.watch(activeAccountIdProvider);
  if (activeId == null) {
    return null;
  }
  if (accounts.isEmpty) {
    return null;
  }
  return accounts.firstWhere(
    (account) => account.id == activeId,
    orElse: () => accounts.first,
  );
});
