class UpdateEmployee {
  final String designation;
  final String department;
  final String status;

  const UpdateEmployee({
    required this.designation,
    required this.department,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'designation': designation,
        'department': department,
        'status': status,
      };
}
