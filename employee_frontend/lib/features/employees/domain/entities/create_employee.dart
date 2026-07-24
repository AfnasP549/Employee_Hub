class CreateEmployee {
  final String firstName;
  final String lastName;
  final String email;
  final String designation;
  final String department;
  final DateTime dateOfJoining;
  final String status;

  const CreateEmployee({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.designation,
    required this.department,
    required this.dateOfJoining,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'designation': designation,
        'department': department,
        'date_of_joining':
            '${dateOfJoining.year.toString().padLeft(4, '0')}-${dateOfJoining.month.toString().padLeft(2, '0')}-${dateOfJoining.day.toString().padLeft(2, '0')}',
        'status': status,
      };
}
