import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mirzza/models/dashboard_model.dart';
import 'package:mirzza/models/product_performance_forecast_model.dart';
import 'package:mirzza/views/products/top_product_performance_view.dart';

void main() {
  final sampleProduct = DashboardTopProductModel(
    skuCode: 'MK070338_05',
    skuName: 'Mirza Classic Loafer',
    brand: 'Mirza',
    colour: 'Black',
    units: 720,
    revenue: 864000,
    asp: 1200,
    returnPct: 4.5,
  );

  test('ProductSixMonthReport.fromJson uses real API data when present', () {
    final report = ProductSixMonthReport.fromJson({
      'success': true,
      'sku_code': 'MK070338_05',
      'last_6_months': [
        {
          'label': 'Jul 2026',
          'year': 2026,
          'month': 7,
          'units': 120,
          'revenue': 144000,
          'returns': 6,
          'return_rate': 5.0,
        },
      ],
      'next_6_months_prediction': [
        {
          'label': 'Jan 2027',
          'year': 2027,
          'month': 1,
          'predicted_units': 140,
          'predicted_revenue': 168000,
          'confidence_low': 125,
          'confidence_high': 155,
        },
      ],
      'summary': {
        'last_6m_units': 120,
        'last_6m_revenue': 144000,
        'next_6m_predicted_units': 140,
        'next_6m_predicted_revenue': 168000,
        'growth_pct': 16.7,
        'current_stock': 300,
        'weeks_of_cover': 7.5,
        'reorder_week': '2027-02-15',
      },
    }, fallbackProduct: sampleProduct);

    expect(report.isFallback, isFalse);
    expect(report.last6Months.length, 1);
    expect(report.next6MonthsPrediction.length, 1);
    expect(report.growthPct, 16.7);
    expect(report.currentStock, 300);
  });

  test('ProductSixMonthReport.fromJson falls back to dummy data when API arrays are empty', () {
    final report = ProductSixMonthReport.fromJson(
      {'success': true},
      fallbackProduct: sampleProduct,
    );

    expect(report.isFallback, isTrue);
    expect(report.last6Months.length, 6);
    expect(report.next6MonthsPrediction.length, 6);
    expect(report.last6mUnits, greaterThan(0));
    expect(report.next6mPredictedUnits, greaterThan(0));
  });

  testWidgets('TopProductPerformanceView renders 6M performance and forecast screen', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: TopProductPerformanceView(
          product: sampleProduct,
          rank: 1,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mirza Classic Loafer'), findsOneWidget);
    expect(find.text('LAST 6 MONTHS'), findsOneWidget);
    expect(find.text('NEXT 6M FORECAST'), findsOneWidget);
    expect(find.text('Last 6 Months Performance'), findsOneWidget);
    expect(find.text('Next 6 Months Sales Prediction'), findsOneWidget);
    expect(find.text('View Full Product Analytics'), findsOneWidget);
  });
}
