import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/security/biometric_guard.dart';
import 'account.dart';
import 'account_state.dart';
import 'accounts_controller.dart';
import 'add_account_flow.dart';
import '../web/web_container_screen.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(sharedPrefsProvider);

    return prefs.when(
      data: (_) => const _AccountsView(),
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: Center(child: Text('Fehler beim Laden: $error')),
      ),
    );
  }
}

class _AccountsView extends ConsumerWidget {
  const _AccountsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsControllerProvider);
    final activeAccount = ref.watch(activeAccountProvider);
    final addFlow = const AddAccountFlow();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Accounts'),
        actions: [
          if (accounts.isNotEmpty)
            _AccountSwitcher(
              accounts: accounts,
              activeAccountId: activeAccount?.id,
              onChanged: (value) {
                ref.read(activeAccountIdProvider.notifier).state = value;
              },
            ),
        ],
      ),
      body: accounts.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              itemCount: accounts.length,
              itemBuilder: (context, index) {
                final account = accounts[index];
                return ListTile(
                  title: Text(account.displayName),
                  subtitle: Text(account.isDefault ? 'Standard' : ''),
                  trailing: PopupMenuButton<_AccountAction>(
                    onSelected: (action) => _onAction(
                      context,
                      ref,
                      account.id,
                      action,
                    ),
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: _AccountAction.rename,
                        child: Text('Umbenennen'),
                      ),
                      const PopupMenuItem(
                        value: _AccountAction.setDefault,
                        child: Text('Als Standard setzen'),
                      ),
                      const PopupMenuItem(
                        value: _AccountAction.logout,
                        child: Text('Logout'),
                      ),
                      const PopupMenuItem(
                        value: _AccountAction.remove,
                        child: Text('Entfernen'),
                      ),
                    ],
                  ),
                  onTap: () async {
                    final guard = BiometricGuard();
                    final ok = await guard.authenticateIfAvailable(
                      reason: 'Bitte bestätigen, um den Account zu öffnen.',
                      context: context,
                    );
                    if (!context.mounted || !ok) {
                      return;
                    }
                    ref.read(activeAccountIdProvider.notifier).state =
                        account.id;
                    Navigator.of(context)
                        .pushNamed(WebContainerScreen.routeName);
                  },
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => addFlow.start(context, ref),
        label: const Text('Konto hinzufügen'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _onAction(
    BuildContext context,
    WidgetRef ref,
    String accountId,
    _AccountAction action,
  ) async {
    switch (action) {
      case _AccountAction.rename:
        await _showRenameDialog(context, ref, accountId);
        break;
      case _AccountAction.setDefault:
        await ref.read(accountsControllerProvider.notifier).setDefault(accountId);
        break;
      case _AccountAction.remove:
        await ref.read(accountsControllerProvider.notifier).removeAccount(accountId);
        break;
      case _AccountAction.logout:
        if (!context.mounted) {
          return;
        }
        Navigator.of(context).pushNamed(
          WebContainerScreen.routeName,
          arguments: WebContainerArguments(
            accountId: accountId,
            forceLogout: true,
          ),
        );
        break;
    }
  }

  Future<void> _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String accountId,
  ) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Account umbenennen'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Neuer Display-Name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Abbrechen'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Speichern'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) {
      return;
    }
    await ref.read(accountsControllerProvider.notifier).renameAccount(
          accountId,
          result,
        );
  }
}

class _AccountSwitcher extends StatelessWidget {
  const _AccountSwitcher({
    required this.accounts,
    required this.activeAccountId,
    required this.onChanged,
  });

  final List<Account> accounts;
  final String? activeAccountId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: activeAccountId,
        onChanged: onChanged,
        items: [
          for (final account in accounts)
            DropdownMenuItem(
              value: account.id as String,
              child: Text(account.displayName as String),
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(
          'Füge dein erstes Konto hinzu, um mit MultiLogin Hub zu starten.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

enum _AccountAction { rename, remove, setDefault, logout }
