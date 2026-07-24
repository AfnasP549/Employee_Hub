import 'package:employee_frontend/features/auth/domain/repositories/auth_repository.dart';

class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<({String accessToken, String refreshToken})> call({
    required String username,
    required String password,
  }) =>
      _repository.login(username: username, password: password);
}
