import 'package:employee_frontend/features/auth/domain/entities/user.dart';
import 'package:employee_frontend/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUseCase {
  final AuthRepository _repository;
  const GetCurrentUserUseCase(this._repository);

  Future<UserEntity> call() => _repository.getCurrentUser();
}
