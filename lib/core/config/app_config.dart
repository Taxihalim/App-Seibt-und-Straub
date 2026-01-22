class AppConfig {
  static const String baseUrl = 'https://portalplus.seibtundstraub.de/main.php';

  /// Heuristik für Login-Status. Anpassbar z. B. URL-Pattern oder Cookie-Name.
  static const LoginSuccessDetection loginSuccessDetection = LoginSuccessDetection(
    successUrlContains: '/dashboard',
    requiredCookieName: 'PHPSESSID',
  );

  static const String? logoutUrl = null;
}

class LoginSuccessDetection {
  const LoginSuccessDetection({
    required this.successUrlContains,
    required this.requiredCookieName,
  });

  final String successUrlContains;
  final String requiredCookieName;
}
