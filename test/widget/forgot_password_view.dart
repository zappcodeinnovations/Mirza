import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mirzza/controllers/auth_controller.dart';
import 'package:mirzza/views/auth/forgot_password_view.dart';

void main() {
  testWidgets('ForgotPasswordView OTP Stepper Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthController(),
        child: const MaterialApp(
          home: ForgotPasswordView(),
        ),
      ),
    );

    // Verify Title and Step 1 Heading
    expect(find.text('Reset Password'), findsOneWidget);
    expect(find.text('Forgot your password?'), findsOneWidget);

    // Verify Email Field & Send OTP Button
    expect(find.byType(TextFormField), findsOneWidget);
    expect(find.text('SEND OTP'), findsOneWidget);
  });
}
