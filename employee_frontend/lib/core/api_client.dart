import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_frontend/core/constants.dart';
import 'package:employee_frontend/core/secure_storage.dart';

// ---------------------------------------------------------------------------
// Providers
// ---------------------------------------------------------------------------

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => SecureStorageService(const FlutterSecureStorage()),
);

final apiClientProvider = Provider<Dio>((ref) {
  final storage = ref.read(secureStorageProvider);
  final dio = Dio(BaseOptions(
    baseUrl: kBaseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  // ── Auth interceptor ────────────────────────────────────────────────────
  // Attaches Bearer token to every request.
  // On 401, attempts one token refresh, then clears auth state.
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.getAccessToken();
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (DioException err, handler) async {
        if (err.response?.statusCode == 401) {
          // Attempt refresh
          final refreshToken = await storage.getRefreshToken();
          if (refreshToken != null) {
            try {
              final response = await Dio(BaseOptions(baseUrl: kBaseUrl)).post(
                '/auth/refresh',
                data: {'refresh_token': refreshToken},
              );
              final newAccess = response.data['access_token'] as String;
              final newRefresh = response.data['refresh_token'] as String;
              await storage.saveAccessToken(newAccess);
              await storage.saveRefreshToken(newRefresh);
              // Retry original request with new token
              err.requestOptions.headers['Authorization'] = 'Bearer $newAccess';
              final retryResponse = await dio.fetch(err.requestOptions);
              return handler.resolve(retryResponse);
            } catch (_) {
              // Refresh failed — clear tokens (caller will redirect to login)
              await storage.clearAll();
            }
          } else {
            await storage.clearAll();
          }
        }
        handler.next(err);
      },
    ),
  );

  return dio;
});
