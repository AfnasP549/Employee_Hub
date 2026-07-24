import 'package:employee_frontend/features/employees/domain/entities/employee.dart';

/// DTO that maps JSON from `GET /employees` and `GET /employees/{id}`.
class EmployeeModel {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String designation;
  final String department;
  final DateTime dateOfJoining;
  final String status;
  final int tenureYears;
  final bool flagGreen;

  const EmployeeModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.designation,
    required this.department,
    required this.dateOfJoining,
    required this.status,
    required this.tenureYears,
    required this.flagGreen,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
        id: json['id'] as String,
        firstName: json['first_name'] as String,
        lastName: json['last_name'] as String,
        email: json['email'] as String,
        designation: json['designation'] as String,
        department: json['department'] as String,
        dateOfJoining: DateTime.parse(json['date_of_joining'] as String),
        status: json['status'] as String,
        tenureYears: json['tenure_years'] as int,
        flagGreen: json['flag_green'] as bool,
      );

  EmployeeEntity toEntity() => EmployeeEntity(
        id: id,
        firstName: firstName,
        lastName: lastName,
        email: email,
        designation: designation,
        department: department,
        dateOfJoining: dateOfJoining,
        status: status,
        tenureYears: tenureYears,
        flagGreen: flagGreen,
      );
}
