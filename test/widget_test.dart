import 'package:flutter_test/flutter_test.dart';
import 'package:mirzza/main.dart';

void main() {
  testWidgets('Demand AI App initialization test', (WidgetTester tester) async {
    // Build Demand AI app
    await tester.pumpWidget(const MyApp());

    // Verify app widget initializes correctly
    expect(find.byType(MyApp), findsOneWidget);
  });
}
