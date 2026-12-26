import 'package:intl/intl.dart';
import 'dashboard_model.dart';

class MonthlyPerformancePoint {
  final String label;
  final int year;
  final int month;
  final int units;
  final double revenue;
  final int returns;
  final double returnRate;

  const MonthlyPerformancePoint({
    required this.label,
    required this.year,
    required this.month,
    required this.units,
    required this.revenue,
    this.returns = 0,
    this.returnRate = 0.0,
  });

  factory MonthlyPerformancePoint.fromJson(Map<String, dynamic> json) {
    return MonthlyPerformancePoint(
      label: json['label']?.toString() ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      units: (json['units'] as num?)?.toInt() ??
          (json['qty'] as num?)?.toInt() ??
          0,
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      returns: (json['returns'] as num?)?.toInt() ?? 0,
      returnRate: (json['return_rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class MonthlyPredictionPoint {
  final String label;
  final int year;
  final int month;
  final int predictedUnits;
  final double predictedRevenue;
  final int? confidenceLow;
  final int? confidenceHigh;

  const MonthlyPredictionPoint({
    required this.label,
    required this.year,
    required this.month,
    required this.predictedUnits,
    required this.predictedRevenue,
    this.confidenceLow,
    this.confidenceHigh,
  });

  factory MonthlyPredictionPoint.fromJson(Map<String, dynamic> json) {
    return MonthlyPredictionPoint(
      label: json['label']?.toString() ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      month: (json['month'] as num?)?.toInt() ?? 0,
      predictedUnits: (json['predicted_units'] as num?)?.toInt() ??
          (json['units'] as num?)?.toInt() ??
          0,
      predictedRevenue: (json['predicted_revenue'] as num?)?.toDouble() ??
          (json['revenue'] as num?)?.toDouble() ??
          0.0,
      confidenceLow: (json['confidence_low'] as num?)?.toInt(),
      confidenceHigh: (json['confidence_high'] as num?)?.toInt(),
    );
  }
}

class ProductSixMonthReport {
  final String skuCode;
  final String skuName;
  final String brand;
  final String colour;
  final List<MonthlyPerformancePoint> last6Months;
  final List<MonthlyPredictionPoint> next6MonthsPrediction;
  final int last6mUnits;
  final double last6mRevenue;
  final int next6mPredictedUnits;
  final double next6mPredictedRevenue;
  final double? growthPct;
  final int currentStock;
  final double weeksOfCover;
  final String reorderWeek;
  final bool isFallback;

  const ProductSixMonthReport({
    required this.skuCode,
    required this.skuName,
    required this.brand,
    required this.colour,
    required this.last6Months,
    required this.next6MonthsPrediction,
    required this.last6mUnits,
    required this.last6mRevenue,
    required this.next6mPredictedUnits,
    required this.next6mPredictedRevenue,
    this.growthPct,
    this.currentStock = 0,
    this.weeksOfCover = 0.0,
    this.reorderWeek = '',
    this.isFallback = false,
  });

  /// Parses API JSON, falling back to `fallbackProduct` dummy data when
  /// API fields are missing or empty (`api_response ?? fallback`).
  factory ProductSixMonthReport.fromJson(
    Map<String, dynamic> json, {
    DashboardTopProductModel? fallbackProduct,
  }) {
    final fallback = fallbackProduct != null
        ? ProductSixMonthReport.fallback(fallbackProduct)
        : null;

    final rawLast6 = (json['last_6_months'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(MonthlyPerformancePoint.fromJson)
        .toList();

    final rawNext6 =
        (json['next_6_months_prediction'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(MonthlyPredictionPoint.fromJson)
            .toList();

    final summary = json['summary'] as Map<String, dynamic>? ?? const {};

    final useLastFallback = rawLast6.isEmpty && fallback != null;
    final useNextFallback = rawNext6.isEmpty && fallback != null;

    final last6 = useLastFallback ? fallback.last6Months : rawLast6;
    final next6 = useNextFallback ? fallback.next6MonthsPrediction : rawNext6;

    final computedLastUnits = last6.fold<int>(0, (s, e) => s + e.units);
    final computedLastRev = last6.fold<double>(0, (s, e) => s + e.revenue);
    final computedNextUnits = next6.fold<int>(
      0,
      (s, e) => s + e.predictedUnits,
    );
    final computedNextRev = next6.fold<double>(
      0,
      (s, e) => s + e.predictedRevenue,
    );

    return ProductSixMonthReport(
      skuCode: json['sku_code']?.toString() ?? fallback?.skuCode ?? '',
      skuName: json['sku_name']?.toString() ?? fallback?.skuName ?? '',
      brand: json['brand']?.toString() ?? fallback?.brand ?? '',
      colour: json['colour']?.toString() ?? fallback?.colour ?? '',
      last6Months: last6,
      next6MonthsPrediction: next6,
      last6mUnits:
          (summary['last_6m_units'] as num?)?.toInt() ?? computedLastUnits,
      last6mRevenue:
          (summary['last_6m_revenue'] as num?)?.toDouble() ?? computedLastRev,
      next6mPredictedUnits:
          (summary['next_6m_predicted_units'] as num?)?.toInt() ??
          computedNextUnits,
      next6mPredictedRevenue:
          (summary['next_6m_predicted_revenue'] as num?)?.toDouble() ??
          computedNextRev,
      growthPct:
          (summary['growth_pct'] as num?)?.toDouble() ?? fallback?.growthPct,
      currentStock:
          (summary['current_stock'] as num?)?.toInt() ??
          fallback?.currentStock ??
          0,
      weeksOfCover:
          (summary['weeks_of_cover'] as num?)?.toDouble() ??
          fallback?.weeksOfCover ??
          0.0,
      reorderWeek:
          summary['reorder_week']?.toString() ?? fallback?.reorderWeek ?? '',
      isFallback: useLastFallback || useNextFallback,
    );
  }

  /// Generates realistic fallback 6M actuals & 6M future predictions
  /// from a `DashboardTopProductModel` when the backend endpoint is not ready.
  factory ProductSixMonthReport.fallback(DashboardTopProductModel product) {
    final now = DateTime.now();
    final baseMonthlyUnits =
        (product.units > 0 ? (product.units / 6).round() : 120).clamp(15, 99999);
    final unitPrice = product.asp > 0
        ? product.asp
        : (product.units > 0 && product.revenue > 0
            ? product.revenue / product.units
            : 1200.0);
    final baseReturnRate = product.returnPct > 0 ? product.returnPct : 4.5;

    const pastWeights = [0.86, 0.92, 0.95, 1.02, 1.06, 1.12];
    const futureWeights = [1.15, 1.18, 1.22, 1.20, 1.26, 1.30];

    final last6 = <MonthlyPerformancePoint>[];
    for (int i = 0; i < 6; i++) {
      final dt = DateTime(now.year, now.month - (5 - i), 1);
      final units = (baseMonthlyUnits * pastWeights[i]).round();
      final rev = units * unitPrice;
      final returns = (units * (baseReturnRate / 100)).round();
      last6.add(
        MonthlyPerformancePoint(
          label: DateFormat('MMM yyyy').format(dt),
          year: dt.year,
          month: dt.month,
          units: units,
          revenue: rev,
          returns: returns,
          returnRate: baseReturnRate,
        ),
      );
    }

    final next6 = <MonthlyPredictionPoint>[];
    for (int i = 0; i < 6; i++) {
      final dt = DateTime(now.year, now.month + (i + 1), 1);
      final predUnits = (baseMonthlyUnits * futureWeights[i]).round();
      final predRev = predUnits * unitPrice;
      next6.add(
        MonthlyPredictionPoint(
          label: DateFormat('MMM yyyy').format(dt),
          year: dt.year,
          month: dt.month,
          predictedUnits: predUnits,
          predictedRevenue: predRev,
          confidenceLow: (predUnits * 0.90).round(),
          confidenceHigh: (predUnits * 1.10).round(),
        ),
      );
    }

    final lastUnits = last6.fold<int>(0, (s, e) => s + e.units);
    final lastRev = last6.fold<double>(0, (s, e) => s + e.revenue);
    final nextUnits = next6.fold<int>(0, (s, e) => s + e.predictedUnits);
    final nextRev = next6.fold<double>(0, (s, e) => s + e.predictedRevenue);
    final growth = lastUnits > 0
        ? double.parse(
            (((nextUnits - lastUnits) / lastUnits) * 100).toStringAsFixed(1),
          )
        : 0.0;

    final reorderDate = DateTime(now.year, now.month + 2, 15);

    return ProductSixMonthReport(
      skuCode: product.skuCode,
      skuName: product.skuName,
      brand: product.brand,
      colour: product.colour,
      last6Months: last6,
      next6MonthsPrediction: next6,
      last6mUnits: lastUnits,
      last6mRevenue: lastRev,
      next6mPredictedUnits: nextUnits,
      next6mPredictedRevenue: nextRev,
      growthPct: growth,
      currentStock: (baseMonthlyUnits * 1.6).round(),
      weeksOfCover: 6.4,
      reorderWeek: DateFormat('yyyy-MM-dd').format(reorderDate),
      isFallback: true,
    );
  }
}
