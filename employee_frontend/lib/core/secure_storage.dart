import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:employee_frontend/core/constants.dart';

/// Thin wrapper around [FlutterSecureStorage] for JWT token persistence.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  const SecureStorageService(this._storage);

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: kAccessTokenKey, value: token);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: kRefreshTokenKey, value: token);

  Future<String?> getAccessToken() => _storage.read(key: kAccessTokenKey);

  Future<String?> getRefreshToken() => _storage.read(key: kRefreshTokenKey);

  Future<void> clearAll() => _storage.deleteAll();
}
