import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'accounts_controller.dart';
import 'account_state.dart';
import '../web/web_container_screen.dart';

class AddAccountFlow {
  const AddAccountFlow();

  Future<void> start(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Neues Konto'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Display-Name (z. B. Geschäftlich)',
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
            child: const Text('Anlegen & Login'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) {
      return;
    }
    await ref.read(accountsControllerProvider.notifier).addAccount(result);
    final accounts = ref.read(accountsControllerProvider);
    final newAccount = accounts.last;
    ref.read(activeAccountIdProvider.notifier).state = newAccount.id;
    if (!context.mounted) {
      return;
    }
    Navigator.of(context).pushNamed(WebContainerScreen.routeName);
  }
}
