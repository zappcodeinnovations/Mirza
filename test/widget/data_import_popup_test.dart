import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mirzza/controllers/dashboard_controller.dart';
import 'package:mirzza/controllers/data_import_controller.dart';
import 'package:mirzza/models/data_import_model.dart';
import 'package:mirzza/services/data_import_service.dart';
import 'package:mirzza/views/dashboard/widgets/data_import_prompt_dialog.dart';
import 'package:mirzza/views/dashboard/widgets/import_status_banner.dart';

class MockDataImportService extends Mock implements DataImportService {}

void main() {
  late MockDataImportService mockService;
  late DataImportController importController;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockService = MockDataImportService();
    when(() => mockService.getPlatforms())
        .thenAnswer((_) async => EcommercePlatformModel.defaultCatalog());
    importController = DataImportController(mockService);
  });

  tearDown(() {
    importController.dispose();
  });

  testWidgets('DataImportPromptDialog shows 4-5 minute notice, Upload & Store tabs', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<DataImportController>.value(
            value: importController,
          ),
          ChangeNotifierProvider<DashboardController>(
            create: (_) => DashboardController(),
          ),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DataImportPromptDialog(isFirstTimePrompt: true),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Import Your Data'), findsOneWidget);
    expect(find.textContaining('4–5 minutes'), findsOneWidget);
    expect(find.text('Upload File'), findsOneWidget);
    expect(find.text('Connect Store'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);

    await tester.tap(find.text('Connect Store'));
    await tester.pumpAndSettle();

    expect(find.text('Shopify'), findsOneWidget);
  });

  testWidgets('ImportStatusBanner renders processing and completed states', (tester) async {
    when(() => mockService.getJobStatus('job_42')).thenAnswer(
      (_) async => const ImportJobModel(
        jobId: 'job_42',
        status: 'processing',
        progressPct: 45,
      ),
    );

    await importController.pollJobStatus('job_42');

    await tester.pumpWidget(
      ChangeNotifierProvider<DataImportController>.value(
        value: importController,
        child: const MaterialApp(
          home: Scaffold(body: ImportStatusBanner()),
        ),
      ),
    );

    expect(find.text('Processing your data (45%)...'), findsOneWidget);

    when(() => mockService.getJobStatus('job_42')).thenAnswer(
      (_) async => const ImportJobModel(
        jobId: 'job_42',
        status: 'completed',
        progressPct: 100,
      ),
    );

    await importController.pollJobStatus('job_42');
    await tester.pump();

    expect(find.text('Your sales data is ready!'), findsOneWidget);
  });
}
