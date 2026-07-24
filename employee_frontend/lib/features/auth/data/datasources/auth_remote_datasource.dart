import 'package:dio/dio.dart';
import 'package:employee_frontend/features/auth/data/models/user_model.dart';

class AuthRemoteDataSource {
  final Dio _dio;
  const AuthRemoteDataSource(this._dio);

  /// POST /auth/login — returns raw token map
  Future<Map<String, String>> login({
    required String username,
    required String password,
  }) async {
    // FastAPI OAuth2PasswordRequestForm requires form-data encoding
    final response = await _dio.post(
      '/auth/login',
      data: FormData.fromMap({
        'username': username,
        'password': password,
        'grant_type': 'password',
      }),
      options: Options(contentType: Headers.formUrlEncodedContentType),
    );
    return {
      'access_token': response.data['access_token'] as String,
      'refresh_token': response.data['refresh_token'] as String,
    };
  }

  /// GET /auth/me — returns the current user DTO
  Future<UserModel> getCurrentUser() async {
    final response = await _dio.get('/auth/me');
    return UserModel.fromJson(response.data as Map<String, dynamic>);
  }
}
