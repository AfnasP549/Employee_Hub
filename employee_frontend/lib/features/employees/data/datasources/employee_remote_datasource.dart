import 'package:dio/dio.dart';
import 'package:employee_frontend/features/employees/data/models/employee_model.dart';
import 'package:employee_frontend/features/employees/domain/entities/create_employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/update_employee.dart';

class EmployeeRemoteDataSource {
  final Dio _dio;
  const EmployeeRemoteDataSource(this._dio);

  Future<List<EmployeeModel>> getEmployees({
    String? statusFilter,
    String? search,
    int? minExperience,
    int? maxExperience,
    String? sortBy,
    int page = 1,
    int pageSize = 20,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
      'page_size': pageSize,
    };
    if (statusFilter != null && statusFilter.isNotEmpty) {
      queryParams['status'] = statusFilter;
    }
    if (search != null && search.isNotEmpty) {
      queryParams['search'] = search;
    }
    if (minExperience != null) {
      queryParams['min_experience'] = minExperience;
    }
    if (maxExperience != null) {
      queryParams['max_experience'] = maxExperience;
    }
    if (sortBy != null && sortBy.isNotEmpty) {
      queryParams['sort_by'] = sortBy;
    }

    final response = await _dio.get('/employees', queryParameters: queryParams);
    final List<dynamic> data = response.data['data'] as List<dynamic>;
    return data
        .map((e) => EmployeeModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<EmployeeModel> getEmployeeById(String id) async {
    final response = await _dio.get('/employees/$id');
    return EmployeeModel.fromJson(response.data as Map<String, dynamic>);
  }

  Future<EmployeeModel> createEmployee(CreateEmployee employee) async {
    final response = await _dio.post('/employees', data: employee.toJson());
    final data = response.data is Map<String, dynamic> && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return EmployeeModel.fromJson(data as Map<String, dynamic>);
  }

  Future<EmployeeModel> updateEmployee(
    String id,
    UpdateEmployee employee,
  ) async {
    final response = await _dio.put('/employees/$id', data: employee.toJson());
    final data = response.data is Map<String, dynamic> && response.data['data'] != null
        ? response.data['data']
        : response.data;
    return EmployeeModel.fromJson(data as Map<String, dynamic>);
  }
}
