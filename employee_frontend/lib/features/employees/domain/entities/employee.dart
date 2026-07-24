// Domain entity — pure Dart, zero Flutter/dio/Riverpod imports.
class EmployeeEntity {
  final String id;
  final String firstName;
  final String lastName;
  final String email;
  final String designation;
  final String department;
  final DateTime dateOfJoining;
  final String status;        // 'active' | 'inactive'
  final int tenureYears;      // computed server-side
  final bool flagGreen;       // true iff tenure > 5 AND status == active

  const EmployeeEntity({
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

  String get fullName => '$firstName $lastName';
  bool get isActive => status == 'active';
}
