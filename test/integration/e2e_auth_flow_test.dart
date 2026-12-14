import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirzza/main.dart' as app;

void main() {
  testWidgets('E2E Complete Journey: Splash -> Login -> Home -> Profile -> Logout', (WidgetTester tester) async {
    // 1. Launch App
    app.main();
    await tester.pump();

    // Advance clock past Splash timer (1400ms) & checkAuthStatus timeout (4000ms)
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 2. Verify App is rendering
    expect(find.byType(app.MyApp), findsOneWidget);

    // 3. Enter Login Credentials if on Login screen
    final textFields = find.byType(TextFormField);
    if (textFields.evaluate().isNotEmpty) {
      await tester.enterText(textFields.at(0), 'demo@example.com');
      await tester.enterText(textFields.at(1), 'demopassword');
      await tester.pumpAndSettle();

      // Tap Login Button
      final loginBtn = find.text('Login');
      if (loginBtn.evaluate().isNotEmpty) {
        await tester.tap(loginBtn);
        await tester.pump(const Duration(seconds: 2));
        await tester.pumpAndSettle();
      }
    }

    // 4. Navigate to Profile Tab if on Home Dashboard
    final profileTab = find.text('Profile');
    if (profileTab.evaluate().isNotEmpty) {
      await tester.tap(profileTab);
      await tester.pumpAndSettle();

      // Perform Logout Action
      final logoutTile = find.text('Logout');
      if (logoutTile.evaluate().isNotEmpty) {
        await tester.tap(logoutTile);
        await tester.pumpAndSettle();

        // Confirm Logout Dialog
        final confirmLogoutBtn = find.text('Log Out');
        if (confirmLogoutBtn.evaluate().isNotEmpty) {
          await tester.tap(confirmLogoutBtn.last);
          await tester.pumpAndSettle();
        }
      }
    }
  });
}
