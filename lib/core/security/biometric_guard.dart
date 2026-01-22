import 'package:local_auth/local_auth.dart';

class BiometricGuard {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> authenticateIfAvailable({required String reason}) async {
    final canCheck = await _auth.canCheckBiometrics;
    if (!canCheck) {
      return true;
    }
    return _auth.authenticate(
      localizedReason: reason,
      options: const AuthenticationOptions(biometricOnly: true),
    );
  }
}
