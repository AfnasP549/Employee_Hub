import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_frontend/core/api_client.dart';
import 'package:employee_frontend/features/employees/data/datasources/employee_remote_datasource.dart';
import 'package:employee_frontend/features/employees/data/repositories/employee_repository_impl.dart';
import 'package:employee_frontend/features/employees/domain/entities/employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/create_employee.dart';
import 'package:employee_frontend/features/employees/domain/entities/update_employee.dart';
import 'package:employee_frontend/features/employees/domain/usecases/get_employees_usecase.dart';
import 'package:employee_frontend/features/employees/domain/usecases/get_employee_by_id_usecase.dart';

// ---------------------------------------------------------------------------
// DI wiring
// ---------------------------------------------------------------------------

final employeeRemoteDataSourceProvider = Provider<EmployeeRemoteDataSource>(
  (ref) => EmployeeRemoteDataSource(ref.read(apiClientProvider)),
);

final employeeRepositoryProvider = Provider<EmployeeRepositoryImpl>(
  (ref) => EmployeeRepositoryImpl(ref.read(employeeRemoteDataSourceProvider)),
);

final getEmployeesUseCaseProvider = Provider<GetEmployeesUseCase>(
  (ref) => GetEmployeesUseCase(ref.read(employeeRepositoryProvider)),
);

final getEmployeeByIdUseCaseProvider = Provider<GetEmployeeByIdUseCase>(
  (ref) => GetEmployeeByIdUseCase(ref.read(employeeRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Employee list state
// ---------------------------------------------------------------------------

class EmployeeListState {
  final List<EmployeeEntity> employees;
  final bool isLoading;
  final String? errorMessage;
  final String? statusFilter;   // 'active' | 'inactive' | null = all
  final int? minExperience;     // null = no lower bound
  final int? maxExperience;     // null = no upper bound
  final String? sortBy;         // 'exp_desc' | 'exp_asc' | null
  final String searchQuery;

  const EmployeeListState({
    this.employees = const [],
    this.isLoading = false,
    this.errorMessage,
    this.statusFilter,
    this.minExperience,
    this.maxExperience,
    this.sortBy,
    this.searchQuery = '',
  });

  EmployeeListState copyWith({
    List<EmployeeEntity>? employees,
    bool? isLoading,
    String? errorMessage,
    String? statusFilter,
    int? minExperience,
    int? maxExperience,
    String? sortBy,
    String? searchQuery,
    bool clearError = false,
    bool clearStatusFilter = false,
    bool clearMinExperience = false,
    bool clearMaxExperience = false,
    bool clearSortBy = false,
  }) =>
      EmployeeListState(
        employees: employees ?? this.employees,
        isLoading: isLoading ?? this.isLoading,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
        statusFilter:
            clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
        minExperience:
            clearMinExperience ? null : (minExperience ?? this.minExperience),
        maxExperience:
            clearMaxExperience ? null : (maxExperience ?? this.maxExperience),
        sortBy: clearSortBy ? null : (sortBy ?? this.sortBy),
        searchQuery: searchQuery ?? this.searchQuery,
      );
}

class EmployeeListNotifier extends StateNotifier<EmployeeListState> {
  final GetEmployeesUseCase _useCase;
  final EmployeeRepositoryImpl _repository;

  EmployeeListNotifier(this._useCase, this._repository)
      : super(const EmployeeListState()) {
    fetch();
  }

  Future<void> fetch() async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final employees = await _useCase(
        statusFilter: state.statusFilter,
        search: state.searchQuery.isEmpty ? null : state.searchQuery,
        minExperience: state.minExperience,
        maxExperience: state.maxExperience,
        sortBy: state.sortBy,
      );
      state = state.copyWith(employees: employees, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load employees. Please try again.',
      );
    }
  }

  void setSearch(String query) {
    state = state.copyWith(searchQuery: query);
    fetch();
  }

  void setStatusFilter(String? status) {
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
    );
    fetch();
  }

  void setExperienceFilter(int? minExp, int? maxExp) {
    state = state.copyWith(
      minExperience: minExp,
      maxExperience: maxExp,
      clearMinExperience: minExp == null,
      clearMaxExperience: maxExp == null,
    );
    fetch();
  }

  void setSortBy(String? sortBy) {
    state = state.copyWith(
      sortBy: sortBy,
      clearSortBy: sortBy == null,
    );
    fetch();
  }

  Future<void> createEmployee(CreateEmployee employee) async {
    await _repository.createEmployee(employee);
    await fetch();
  }

  Future<void> updateEmployee(String id, UpdateEmployee employee) async {
    await _repository.updateEmployee(id, employee);
    await fetch();
  }
}

final employeeListProvider =
    StateNotifierProvider<EmployeeListNotifier, EmployeeListState>(
  (ref) => EmployeeListNotifier(
    ref.read(getEmployeesUseCaseProvider),
    ref.read(employeeRepositoryProvider),
  ),
);

// ---------------------------------------------------------------------------
// Employee detail state
// ---------------------------------------------------------------------------

final employeeDetailProvider =
    FutureProvider.family<EmployeeEntity, String>((ref, id) {
  return ref.read(getEmployeeByIdUseCaseProvider)(id);
});
