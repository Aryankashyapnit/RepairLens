import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted credential storage reserved for future FastAPI auth sessions.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keySessionToken = 'repairlens_session_token';

  Future<void> saveSessionToken(String token) =>
      _storage.write(key: _keySessionToken, value: token);

  Future<String?> readSessionToken() => _storage.read(key: _keySessionToken);

  Future<void> clearSessionToken() => _storage.delete(key: _keySessionToken);
}
