import 'package:employee_frontend/features/auth/domain/entities/user.dart';
import 'package:employee_frontend/features/auth/domain/repositories/auth_repository.dart';
import 'package:employee_frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:employee_frontend/features/auth/data/datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  const AuthRepositoryImpl(this._remote, this._local);

  @override
  Future<({String accessToken, String refreshToken})> login({
    required String username,
    required String password,
  }) async {
    final tokens = await _remote.login(username: username, password: password);
    await _local.saveTokens(
      accessToken: tokens['access_token']!,
      refreshToken: tokens['refresh_token']!,
    );
    return (
      accessToken: tokens['access_token']!,
      refreshToken: tokens['refresh_token']!,
    );
  }

  @override
  Future<UserEntity> getCurrentUser() async {
    final model = await _remote.getCurrentUser();
    return model.toEntity();
  }

  @override
  Future<void> logout() => _local.clearTokens();
}
