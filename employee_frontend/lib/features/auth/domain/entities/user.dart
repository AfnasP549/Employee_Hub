// Domain entity — pure Dart, zero Flutter/dio/Riverpod imports.
class UserEntity {
  final String id;
  final String username;
  final String email;
  final String role;

  const UserEntity({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });
}
