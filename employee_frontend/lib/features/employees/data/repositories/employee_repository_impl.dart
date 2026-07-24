import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/create_employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/update_employee.dart';
import 'package:employee_frontend/features/employees/domain/repositories/employee_repository.dart';
import 'package:employee_frontend/features/employees/data/datasources/employee_remote_datasource.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  final EmployeeRemoteDataSource _remote;
  const EmployeeRepositoryImpl(this._remote);

  @override
  Future<List<EmployeeEntity>> getEmployees({
    String? statusFilter,
    String? search,
    int? minExperience,
    int? maxExperience,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  }) async {
    final models = await _remote.getEmployees(
      statusFilter: statusFilter,
      search: search,
      minExperience: minExperience,
      maxExperience: maxExperience,
      sortBy: sortBy,
      page: page,
      pageSize: pageSize,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<EmployeeEntity> getEmployeeById(String id) async {
    final model = await _remote.getEmployeeById(id);
    return model.toEntity();
  }

  @override
  Future<EmployeeEntity> createEmployee(CreateEmployee employee) async {
    final model = await _remote.createEmployee(employee);
    return model.toEntity();
  }

  @override
  Future<EmployeeEntity> updateEmployee(
    String id,
    UpdateEmployee employee,
  ) async {
    final model = await _remote.updateEmployee(id, employee);
    return model.toEntity();
  }
}
