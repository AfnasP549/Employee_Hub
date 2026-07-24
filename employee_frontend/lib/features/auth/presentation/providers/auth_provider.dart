import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:employee_frontend/core/api_client.dart';
import 'package:employee_frontend/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:employee_frontend/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:employee_frontend/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:employee_frontend/features/auth/domain/usecases/login_usecase.dart';
import 'package:employee_frontend/features/auth/domain/usecases/get_current_user_usecase.dart';

// ---------------------------------------------------------------------------
// DI wiring — data sources → repository impl → use cases
// ---------------------------------------------------------------------------

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>(
  (ref) => AuthRemoteDataSource(ref.read(apiClientProvider)),
);

final authLocalDataSourceProvider = Provider<AuthLocalDataSource>(
  (ref) => AuthLocalDataSource(ref.read(secureStorageProvider)),
);

final authRepositoryProvider = Provider<AuthRepositoryImpl>(
  (ref) => AuthRepositoryImpl(
    ref.read(authRemoteDataSourceProvider),
    ref.read(authLocalDataSourceProvider),
  ),
);

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.read(authRepositoryProvider)),
);

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>(
  (ref) => GetCurrentUserUseCase(ref.read(authRepositoryProvider)),
);

// ---------------------------------------------------------------------------
// Auth state notifier
// ---------------------------------------------------------------------------

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final String? errorMessage;

  const AuthState({this.status = AuthStatus.unknown, this.errorMessage});

  AuthState copyWith({AuthStatus? status, String? errorMessage}) => AuthState(
        status: status ?? this.status,
        errorMessage: errorMessage,
      );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final LoginUseCase _loginUseCase;
  final AuthRepositoryImpl _authRepository;

  AuthNotifier(this._loginUseCase, this._authRepository)
      : super(const AuthState()) {
    _checkAuthStatus();
  }

  Future<void> _checkAuthStatus() async {
    try {
      await _authRepository.getCurrentUser();
      state = state.copyWith(status: AuthStatus.authenticated);
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  Future<void> login(String username, String password) async {
    try {
      await _loginUseCase(username: username, password: password);
      state = state.copyWith(status: AuthStatus.authenticated, errorMessage: null);
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: _parseError(e),
      );
    }
  }

  Future<void> logout() async {
    await _authRepository.logout();
    state = state.copyWith(status: AuthStatus.unauthenticated, errorMessage: null);
  }

  String _parseError(Object e) {
    if (e.toString().contains('401') || e.toString().contains('Incorrect')) {
      return 'Invalid username or password';
    }
    if (e.toString().contains('SocketException') ||
        e.toString().contains('connection')) {
      return 'Cannot connect to server. Check your network.';
    }
    return 'Something went wrong. Please try again.';
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>(
  (ref) => AuthNotifier(
    ref.read(loginUseCaseProvider),
    ref.read(authRepositoryProvider),
  ),
);
