import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/security/biometric_guard.dart';
import '../accounts/account_state.dart';
import 'web_session_registry.dart';

class WebContainerScreen extends ConsumerStatefulWidget {
  const WebContainerScreen({super.key});

  static const routeName = '/web';

  @override
  ConsumerState<WebContainerScreen> createState() => _WebContainerScreenState();
}

class _WebContainerScreenState extends ConsumerState<WebContainerScreen>
    with WidgetsBindingObserver {
  final _cookieManager = WebViewCookieManager();
  WebViewController? _controller;
  String? _boundAccountId;
  DateTime _lastActive = DateTime.now();
  Timer? _autoLockTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller = null;
    _autoLockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkAutoLock();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _autoLockTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAutoLock();
    }
  }

  Future<void> _checkAutoLock() async {
    final now = DateTime.now();
    if (now.difference(_lastActive) < const Duration(minutes: 5)) {
      return;
    }
    final guard = BiometricGuard();
    final ok = await guard.authenticateIfAvailable(
      reason: 'Bitte bestätigen, um fortzufahren.',
      context: context,
    );
    if (!mounted || !ok) {
      return;
    }
    _lastActive = DateTime.now();
  }

  Future<void> _handleLoginDetection(String url) async {
    if (url.contains(AppConfig.loginSuccessDetection.successUrlContains)) {
      return;
    }
    final cookieString =
        await _controller.runJavaScriptReturningResult('document.cookie');
    final hasCookie = cookieString
        .toString()
        .contains(AppConfig.loginSuccessDetection.requiredCookieName);
    if (!hasCookie) {
      return;
    }
  }

  Future<void> _logoutAndClear() async {
    await _cookieManager.clearCookies();
    await _controller?.runJavaScript(
      'localStorage.clear(); sessionStorage.clear();',
    );
    await _controller?.loadRequest(Uri.parse(AppConfig.baseUrl));
  }

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)?.settings.arguments as WebContainerArguments?;
    final activeAccount = ref.watch(activeAccountProvider);
    final accountId = args?.accountId ?? activeAccount?.id;
    final registry = ref.watch(webSessionRegistryProvider);

    if (accountId == null) {
      return const Scaffold(
        body: Center(child: Text('Kein aktiver Account gewählt.')),
      );
    }

    if (_boundAccountId != accountId) {
      _controller = registry.controllerForAccount(accountId)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (url) async {
              _lastActive = DateTime.now();
              await _handleLoginDetection(url);
            },
          ),
        );
      _boundAccountId = accountId;
    }

    if (args?.forceLogout == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _logoutAndClear();
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(activeAccount?.displayName ?? 'Web'),
        actions: [
          IconButton(
            onPressed: () => _controller?.reload(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: _logoutAndClear,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          _lastActive = DateTime.now();
          await _controller?.reload();
        },
        child: WebViewWidget(controller: _controller!),
      ),
    );
  }
}

class WebContainerArguments {
  WebContainerArguments({required this.accountId, this.forceLogout = false});

  final String accountId;
  final bool forceLogout;
}
