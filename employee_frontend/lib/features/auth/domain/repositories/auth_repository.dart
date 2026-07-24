import 'package:employee_frontend/features/auth/domain/entities/user.dart';

/// Abstract contract — implemented by [AuthRepositoryImpl] in the data layer.
/// The domain layer depends on this interface; the data layer implements it.
abstract class AuthRepository {
  Future<({String accessToken, String refreshToken})> login({
    required String username,
    required String password,
  });

  Future<UserEntity> getCurrentUser();

  Future<void> logout();
}
