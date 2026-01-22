import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/config/app_config.dart';

final webSessionRegistryProvider = Provider<WebSessionRegistry>((ref) {
  return WebSessionRegistry();
});

class WebSessionRegistry {
  final Map<String, WebViewController> _controllers = {};

  WebViewController controllerForAccount(String accountId) {
    return _controllers.putIfAbsent(accountId, () {
      return WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadRequest(Uri.parse(AppConfig.baseUrl));
    });
  }

  void clearAccount(String accountId) {
    _controllers.remove(accountId);
  }
}
