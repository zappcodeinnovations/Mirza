import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:mirzza/controllers/dashboard_controller.dart';
import 'package:mirzza/controllers/chat_controller.dart';
import 'package:mirzza/views/dashboard/dashboard_view.dart';

void main() {
  testWidgets('DashboardView Component Test', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => DashboardController()),
          ChangeNotifierProvider(create: (_) => ChatController()),
        ],
        child: const MaterialApp(
          home: DashboardView(),
        ),
      ),
    );

    // Verify Dashboard Widget builds
    expect(find.byType(DashboardView), findsOneWidget);
  });
}
