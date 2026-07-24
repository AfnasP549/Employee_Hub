import 'package:employee_frontend/core/secure_storage.dart';

class AuthLocalDataSource {
  final SecureStorageService _storage;
  const AuthLocalDataSource(this._storage);

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    await _storage.saveAccessToken(accessToken);
    await _storage.saveRefreshToken(refreshToken);
  }

  Future<bool> hasAccessToken() async {
    final token = await _storage.getAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearTokens() => _storage.clearAll();
}
