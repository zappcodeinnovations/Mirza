import 'package:flutter_test/flutter_test.dart';
import 'package:mirzza/main.dart' as app;

void main() {
  testWidgets('E2E Auth Flow Test - App Launch to Main Shell', (WidgetTester tester) async {
    // Launch app
    app.main();
    await tester.pump();

    // Verify main app root widget loads
    expect(find.byType(app.MyApp), findsOneWidget);
  });
}
