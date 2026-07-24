import 'package:employee_frontend/features/auth/domain/entities/user.dart';

/// DTO that maps the JSON response from `GET /auth/me` to a domain entity.
class UserModel {
  final String id;
  final String username;
  final String email;
  final String role;

  const UserModel({
    required this.id,
    required this.username,
    required this.email,
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        username: json['username'] as String,
        email: json['email'] as String,
        role: json['role'] as String,
      );

  UserEntity toEntity() => UserEntity(
        id: id,
        username: username,
        email: email,
        role: role,
      );
}
