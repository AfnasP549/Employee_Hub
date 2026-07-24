import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/repositories/employee_repository.dart';

class GetEmployeeByIdUseCase {
  final EmployeeRepository _repository;
  const GetEmployeeByIdUseCase(this._repository);

  Future<EmployeeEntity> call(String id) => _repository.getEmployeeById(id);
}
