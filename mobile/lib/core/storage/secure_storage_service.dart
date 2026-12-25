import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Encrypted credential storage for backend session-scoped Bearer tokens.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const _keySessionId = 'repairlens_session_id';
  static const _keySessionToken = 'repairlens_session_token';
  static const _keyBetaInviteCode = 'repairlens_beta_invite_code';

  Future<void> saveBetaInviteCode(String code) =>
      _storage.write(key: _keyBetaInviteCode, value: code.trim());

  Future<String?> readBetaInviteCode() => _storage.read(key: _keyBetaInviteCode);

  Future<void> clearBetaInviteCode() => _storage.delete(key: _keyBetaInviteCode);

  Future<void> saveSession({
    required String sessionId,
    required String token,
  }) async {
    await _storage.write(key: _keySessionId, value: sessionId);
    await _storage.write(key: _keySessionToken, value: token);
  }

  Future<String?> readSessionId() => _storage.read(key: _keySessionId);

  Future<String?> readSessionToken() => _storage.read(key: _keySessionToken);

  Future<void> saveSessionToken(String token) =>
      _storage.write(key: _keySessionToken, value: token);

  Future<void> clearSession() async {
    await _storage.delete(key: _keySessionId);
    await _storage.delete(key: _keySessionToken);
  }

  Future<void> clearSessionToken() => clearSession();
}
