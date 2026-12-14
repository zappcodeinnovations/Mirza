import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mirzza/controllers/auth_controller.dart';
import 'package:mirzza/views/auth/register_view.dart';

void main() {
  testWidgets('RegisterView 3-Field Signup Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthController(),
        child: const MaterialApp(
          home: RegisterView(),
        ),
      ),
    );

    // Verify Title
    expect(find.text('Create Account'), findsOneWidget);

    // Verify 3 Input Fields: Email Address, Password, Confirm Password
    expect(find.byType(TextFormField), findsNWidgets(3));
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);

    // Verify Register Button
    expect(find.text('REGISTER'), findsOneWidget);
  });
}
