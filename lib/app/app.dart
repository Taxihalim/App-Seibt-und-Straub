import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/accounts/accounts_screen.dart';
import '../features/web/web_container_screen.dart';

class MultiLoginHubApp extends ConsumerWidget {
  const MultiLoginHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'MultiLogin Hub',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routes: {
        '/': (_) => const AccountsScreen(),
        WebContainerScreen.routeName: (_) => const WebContainerScreen(),
      },
    );
  }
}
