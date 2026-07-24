import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/create_employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/update_employee.dart';

/// Abstract contract for employee data access.
/// Implemented by [EmployeeRepositoryImpl] in the data layer.
abstract class EmployeeRepository {
  Future<List<EmployeeEntity>> getEmployees({
    String? statusFilter,
    String? search,
    int? minExperience,
    int? maxExperience,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  });

  Future<EmployeeEntity> getEmployeeById(String id);

  Future<EmployeeEntity> createEmployee(CreateEmployee employee);

  Future<EmployeeEntity> updateEmployee(String id, UpdateEmployee employee);
}
