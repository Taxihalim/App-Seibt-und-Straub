import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricGuard {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> authenticateIfAvailable({
    required String reason,
    BuildContext? context,
  }) async {
    try {
      final isSupported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!isSupported || !canCheck) {
        _showMessage(context, 'Biometrie nicht verfügbar. Geräte-PIN verwenden.');
        return _auth.authenticate(
          localizedReason: reason,
          options: const AuthenticationOptions(biometricOnly: false),
        );
      }
      return _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(biometricOnly: true),
      );
    } on PlatformException catch (error) {
      if (error.code == 'NotAvailable' || error.code == 'NotEnrolled') {
        _showMessage(context, 'Biometrie nicht verfügbar. Geräte-PIN verwenden.');
        try {
          return await _auth.authenticate(
            localizedReason: reason,
            options: const AuthenticationOptions(biometricOnly: false),
          );
        } on PlatformException {
          return true;
        }
      }
      _showMessage(context, 'Authentifizierung nicht möglich.');
      return false;
    }
  }

  void _showMessage(BuildContext? context, String message) {
    if (context == null) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
