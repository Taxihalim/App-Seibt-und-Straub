import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureSessionStorage {
  static const _storage = FlutterSecureStorage();

  Future<void> writeSessionToken(String accountId, String token) {
    return _storage.write(key: _tokenKey(accountId), value: token);
  }

  Future<String?> readSessionToken(String accountId) {
    return _storage.read(key: _tokenKey(accountId));
  }

  Future<void> deleteSessionToken(String accountId) {
    return _storage.delete(key: _tokenKey(accountId));
  }

  String _tokenKey(String accountId) => 'session_token_$accountId';
}
