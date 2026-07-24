import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:employee_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:employee_frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:employee_frontend/features/employees/presentation/screens/employee_list_screen.dart';
import 'package:employee_frontend/features/employees/presentation/screens/employee_detail_screen.dart';
import 'package:employee_frontend/features/employees/presentation/screens/create_employee_screen.dart';
import 'package:employee_frontend/features/employees/presentation/screens/edit_employee_screen.dart';

void main() {
  runApp(const ProviderScope(child: EmployeeApp()));
}

// ---------------------------------------------------------------------------
// Router
// ---------------------------------------------------------------------------
final _routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isLogin = state.matchedLocation == '/login';
      final isAuthenticated =
          authState.status == AuthStatus.authenticated;
      final isUnknown = authState.status == AuthStatus.unknown;

      if (isUnknown) return null; // still checking
      if (!isAuthenticated && !isLogin) return '/login';
      if (isAuthenticated && isLogin) return '/employees';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/employees',
        builder: (_, __) => const EmployeeListScreen(),
      ),
      GoRoute(
        path: '/employees/new',
        builder: (_, __) => const CreateEmployeeScreen(),
      ),
      GoRoute(
        path: '/employees/:id/edit',
        builder: (_, state) =>
            EditEmployeeScreen(employeeId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/employees/:id',
        builder: (_, state) =>
            EmployeeDetailScreen(employeeId: state.pathParameters['id']!),
      ),
    ],
  );
});

// ---------------------------------------------------------------------------
// App
// ---------------------------------------------------------------------------
class EmployeeApp extends ConsumerWidget {
  const EmployeeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(_routerProvider);

    return MaterialApp.router(
      title: 'Employee Hub',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6C63FF),
          brightness: Brightness.dark,
        ),
        textTheme: GoogleFonts.outfitTextTheme(
          ThemeData.dark().textTheme,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F1A),
      ),
    );
  }
}
