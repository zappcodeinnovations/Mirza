import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mirzza/controllers/data_import_controller.dart';
import 'package:mirzza/models/data_import_model.dart';
import 'package:mirzza/services/data_import_service.dart';

class MockDataImportService extends Mock implements DataImportService {}

void main() {
  late MockDataImportService mockService;
  late DataImportController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    mockService = MockDataImportService();
    controller = DataImportController(mockService);
  });

  tearDown(() {
    controller.dispose();
  });

  test('DataSourceStatusModel parses imported data and connected platforms', () {
    final model = DataSourceStatusModel.fromJson({
      'has_imported_data': false,
      'connected_platforms': [
        {
          'id': 'shopify',
          'name': 'Shopify',
          'status': 'connected',
          'store_name': 'mirza.myshopify.com',
        },
      ],
    });

    expect(model.hasImportedData, isFalse);
    expect(model.connectedPlatforms.length, 1);
    expect(model.hasAnyDataSource, isTrue);
  });

  test('checkShouldShowImportPopup returns false when user already has data', () async {
    when(() => mockService.getDataSourceStatus()).thenAnswer(
      (_) async => const DataSourceStatusModel(hasImportedData: true),
    );

    final shouldShow = await controller.checkShouldShowImportPopup();
    expect(shouldShow, isFalse);
  });

  test('checkShouldShowImportPopup returns true when user has no data', () async {
    when(() => mockService.getDataSourceStatus()).thenAnswer(
      (_) async => const DataSourceStatusModel(hasImportedData: false),
    );

    final shouldShow = await controller.checkShouldShowImportPopup();
    expect(shouldShow, isTrue);
  });

  test('checkShouldShowImportPopup returns false after user skips', () async {
    await controller.skipImportPopup();
    final shouldShow = await controller.checkShouldShowImportPopup();
    expect(shouldShow, isFalse);
    verifyNever(() => mockService.getDataSourceStatus());
  });

  test('pollJobStatus invokes completion callback when job completes', () async {
    var completed = false;
    controller.setOnJobCompleted(() => completed = true);

    when(() => mockService.getJobStatus('job_1')).thenAnswer(
      (_) async => const ImportJobModel(
        jobId: 'job_1',
        status: 'completed',
        progressPct: 100,
      ),
    );

    await controller.pollJobStatus('job_1');

    expect(controller.activeJob?.isCompleted, isTrue);
    expect(completed, isTrue);
  });
}
