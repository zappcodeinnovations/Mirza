import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

import 'package:mirzza/controllers/chat_controller.dart';
import 'package:mirzza/models/chat_model.dart';
import 'package:mirzza/services/chat_service.dart';
import 'package:mirzza/views/chat/chat_view.dart';
import 'package:mirzza/views/chat/widgets/floating_chat_bot.dart';

class MockChatService extends Mock implements ChatService {}

void main() {
  test('ChatApiResponse parses structured KPIs, stock card, chart, table, and suggestions', () {
    final res = ChatApiResponse.fromJson({
      'success': true,
      'answer': 'Summary for MK070338_05',
      'stock_card': {
        'sku_code': 'MK070338_05',
        'sku_name': 'Classic Loafer',
        'total_stock': 420,
        'online_stock': 180,
        'warehouse_stock': 200,
        'other_stock': 40,
        'comment': 'Healthy stock',
      },
      'kpis': [
        {'label': 'Last 6M Units', 'value': '1,240'},
      ],
      'chart': {
        'title': '6M Trend',
        'type': 'bar',
        'labels': ['Jul', 'Aug'],
        'values': [100, 150],
      },
      'table': {
        'headers': ['Month', 'Units'],
        'rows': [
          ['Jul', '100'],
        ],
      },
      'suggestions': ['Predict next 6 months'],
    });

    expect(res.success, isTrue);
    expect(res.stockCard?.sku, 'MK070338_05');
    expect(res.stockCard?.totalStock, 420);
    expect(res.kpis.length, 1);
    expect(res.chart?.labels, ['Jul', 'Aug']);
    expect(res.table?.rows.length, 1);
    expect(res.suggestions, ['Predict next 6 months']);
  });

  testWidgets('ChatView renders initial suggestions and rich structured bot reply', (tester) async {
    final mockService = MockChatService();
    when(
      () => mockService.askChatbot(
        question: any(named: 'question'),
        context: any(named: 'context'),
        history: any(named: 'history'),
      ),
    ).thenAnswer(
      (_) async => ChatApiResponse(
        success: true,
        answer: 'Here is the stock breakdown.',
        stockCard: StockCardData(
          sku: 'MK070338_05',
          name: 'Classic Loafer',
          totalStock: 420,
          onlineStock: 180,
          warehouseStock: 200,
          otherStock: 40,
          comment: 'Healthy stock',
        ),
        kpis: const [ChatKpiItem(label: 'Last 6M Units', value: '1,240')],
        suggestions: const ['Predict next 6 months'],
      ),
    );

    final controller = ChatController(mockService);

    await tester.pumpWidget(
      ChangeNotifierProvider<ChatController>.value(
        value: controller,
        child: const MaterialApp(home: ChatView()),
      ),
    );

    expect(find.text('Demand AI Assistant'), findsOneWidget);
    expect(find.text('Show top 10 products'), findsOneWidget);

    await tester.tap(find.text('Show top 10 products'));
    await tester.pumpAndSettle();

    expect(find.text('Here is the stock breakdown.'), findsOneWidget);
    expect(find.text('MK070338_05'), findsOneWidget);
    expect(find.text('1,240'), findsOneWidget);
    expect(find.text('Predict next 6 months'), findsOneWidget);
  });

  testWidgets('Tapping FloatingChatBot opens full-screen ChatView', (tester) async {
    final controller = ChatController(MockChatService());

    await tester.pumpWidget(
      ChangeNotifierProvider<ChatController>.value(
        value: controller,
        child: const MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                FloatingChatBot(),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(FloatingChatBot));
    await tester.pumpAndSettle();

    expect(find.byType(ChatView), findsOneWidget);
  });
}
