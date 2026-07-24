import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:employee_frontend/main.dart';

void main() {
  testWidgets('shows the login screen for an unauthenticated user',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: EmployeeApp()));

    await tester.pump();

    expect(find.text('Sign in to access your team'), findsOneWidget);
  });
}
