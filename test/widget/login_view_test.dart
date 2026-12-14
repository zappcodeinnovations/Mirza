import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mirzza/controllers/auth_controller.dart';
import 'package:mirzza/views/auth/login_view.dart';

void main() {
  testWidgets('LoginView UI Component Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthController(),
        child: const MaterialApp(
          home: LoginView(),
        ),
      ),
    );

    // Verify Welcome Title
    expect(find.text('Welcome to Demand AI'), findsOneWidget);

    // Verify Email and Password input fields
    expect(find.byType(TextFormField), findsNWidgets(2));

    // Verify Buttons
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Register Business'), findsOneWidget);
  });
}
