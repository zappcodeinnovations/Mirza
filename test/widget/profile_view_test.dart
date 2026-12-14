import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mirzza/controllers/auth_controller.dart';
import 'package:mirzza/views/profile/profile_view.dart';

void main() {
  testWidgets('ProfileView Component Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthController(),
        child: const MaterialApp(
          home: ProfileView(),
        ),
      ),
    );

    // Verify Title
    expect(find.text('My Account'), findsWidgets);

    // Verify Section Headings & Action Button
    expect(find.text('Profile Information'), findsOneWidget);
    expect(find.text('Account Management'), findsOneWidget);
  });
}
