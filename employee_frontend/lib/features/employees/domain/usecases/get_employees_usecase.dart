import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/repositories/employee_repository.dart';

class GetEmployeesUseCase {
  final EmployeeRepository _repository;
  const GetEmployeesUseCase(this._repository);

  Future<List<EmployeeEntity>> call({
    String? statusFilter,
    String? search,
    int? minExperience,
    int? maxExperience,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  }) =>
      _repository.getEmployees(
        statusFilter: statusFilter,
        search: search,
        minExperience: minExperience,
        maxExperience: maxExperience,
        sortBy: sortBy,
        page: page,
        pageSize: pageSize,
      );
}
