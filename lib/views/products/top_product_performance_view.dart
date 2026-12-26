import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../controllers/dashboard_controller.dart';
import '../../core/app_icons.dart';
import '../../core/app_theme.dart';
import '../../models/dashboard_model.dart';
import '../../models/product_performance_forecast_model.dart';
import 'product_analytics_view.dart';

class TopProductPerformanceView extends StatefulWidget {
  final DashboardTopProductModel product;
  final int rank;

  const TopProductPerformanceView({
    super.key,
    required this.product,
    required this.rank,
  });

  @override
  State<TopProductPerformanceView> createState() =>
      _TopProductPerformanceViewState();
}

class _TopProductPerformanceViewState extends State<TopProductPerformanceView> {
  ProductSixMonthReport? _report;
  bool _isLoading = true;
  bool _showRevenue = false;

  final _currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
  final _numberFormat = NumberFormat.decimalPattern();

  @override
  void initState() {
    super.initState();
    _loadReport();
  }

  Future<void> _loadReport({bool forceRefresh = false}) async {
    setState(() => _isLoading = true);
    try {
      DashboardController? dashboardCtrl;
      try {
        dashboardCtrl = context.read<DashboardController>();
      } catch (_) {}

      final report = dashboardCtrl != null
          ? await dashboardCtrl.getProductSixMonthReport(
              widget.product,
              forceRefresh: forceRefresh,
            )
          : ProductSixMonthReport.fallback(widget.product);

      if (mounted) {
        setState(() {
          _report = report;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _report = ProductSixMonthReport.fallback(widget.product);
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: AppBar(
        backgroundColor: AppTheme.cardSurface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.product.skuName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepNavy,
              ),
            ),
            Text(
              widget.product.skuCode,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(AppIcons.refresh, color: AppTheme.primaryBlue),
            onPressed: () => _loadReport(forceRefresh: true),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppTheme.borderColor),
        ),
      ),
      body: _isLoading || report == null
          ? const Center(
              child: CircularProgressIndicator(color: AppTheme.primaryBlue),
            )
          : RefreshIndicator(
              onRefresh: () => _loadReport(forceRefresh: true),
              color: AppTheme.primaryBlue,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (report.isFallback) _buildFallbackNotice(),
                    _buildProductHeaderCard(report),
                    const SizedBox(height: 14),
                    _buildComparisonCards(report),
                    const SizedBox(height: 16),
                    _buildMetricToggle(),
                    const SizedBox(height: 12),
                    _buildCombinedChartCard(report),
                    const SizedBox(height: 18),
                    _buildLastSixMonthsSection(report),
                    const SizedBox(height: 18),
                    _buildNextSixMonthsSection(report),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductAnalyticsView(
                              skuCode: widget.product.skuCode,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text(
                        'View Full Product Analytics',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildFallbackNotice() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.softPurpleBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.aiPurple.withValues(alpha: 0.25)),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: AppTheme.aiPurple, size: 17),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Preview mode: showing estimated 6-month history & forecast until backend forecast API is connected.',
              style: TextStyle(
                fontSize: 11.5,
                color: AppTheme.deepNavy,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductHeaderCard(ProductSixMonthReport report) {
    final p = widget.product;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.softBlueBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Top #${widget.rank}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (p.brand.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.subtleSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    p.brand,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              const Spacer(),
              Text(
                'ASP ${_currencyFormat.format(p.asp)}',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.deepNavy,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _miniInfoTile(
                'Current Stock',
                '${_numberFormat.format(report.currentStock)} units',
                AppTheme.primaryBlue,
              ),
              const SizedBox(width: 8),
              _miniInfoTile(
                'Stock Cover',
                '${report.weeksOfCover.toStringAsFixed(1)} wks',
                AppTheme.successGreen,
              ),
              const SizedBox(width: 8),
              _miniInfoTile(
                'Return Rate',
                '${p.returnPct.toStringAsFixed(1)}%',
                AppTheme.errorRed,
              ),
            ],
          ),
          if (report.reorderWeek.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(
                  Icons.event_available_outlined,
                  size: 15,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Recommended Reorder Date: ${report.reorderWeek}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _miniInfoTile(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: AppTheme.subtleSurface,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: AppTheme.textMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCards(ProductSixMonthReport report) {
    final growth = report.growthPct ?? 0.0;
    final isPositive = growth >= 0;

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.cardDecoration(radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'LAST 6 MONTHS',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryBlue,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${_numberFormat.format(report.last6mUnits)} units',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _currencyFormat.format(report.last6mRevenue),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.successGreen,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: AppTheme.cardDecoration(radius: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'NEXT 6M FORECAST',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.aiPurple,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    if (report.growthPct != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isPositive
                              ? AppTheme.softGreenBg
                              : AppTheme.softRedBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${isPositive ? '+' : ''}${growth.toStringAsFixed(1)}%',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: isPositive
                                ? AppTheme.successGreen
                                : AppTheme.errorRed,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_numberFormat.format(report.next6mPredictedUnits)} units',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepNavy,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  _currencyFormat.format(report.next6mPredictedRevenue),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.aiPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricToggle() {
    return Row(
      children: [
        const Expanded(
          child: Text(
            '12-Month Performance & Forecast',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepNavy,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppTheme.subtleSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            children: [
              _togglePill('Units', !_showRevenue, () {
                setState(() => _showRevenue = false);
              }),
              _togglePill('Revenue', _showRevenue, () {
                setState(() => _showRevenue = true);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _togglePill(String label, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: active ? AppTheme.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildCombinedChartCard(ProductSixMonthReport report) {
    final last = report.last6Months;
    final next = report.next6MonthsPrediction;

    final allLabels = <String>[
      ...last.map((e) => e.label.split(' ').first),
      ...next.map((e) => e.label.split(' ').first),
    ];

    final actualSpots = <FlSpot>[
      for (int i = 0; i < last.length; i++)
        FlSpot(
          i.toDouble(),
          _showRevenue ? last[i].revenue : last[i].units.toDouble(),
        ),
    ];

    final predictedSpots = <FlSpot>[
      if (actualSpots.isNotEmpty && next.isNotEmpty) actualSpots.last,
      for (int i = 0; i < next.length; i++)
        FlSpot(
          (last.length + i).toDouble(),
          _showRevenue
              ? next[i].predictedRevenue
              : next[i].predictedUnits.toDouble(),
        ),
    ];

    final allValues = [
      ...actualSpots.map((s) => s.y),
      ...predictedSpots.map((s) => s.y),
    ];
    final maxY = allValues.fold<double>(0, (m, v) => v > m ? v : m);
    final safeMaxY = maxY <= 0 ? 100.0 : maxY * 1.2;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
      decoration: AppTheme.cardDecoration(radius: 18),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legendDot('Actual (Last 6M)', AppTheme.primaryBlue, false),
              const SizedBox(width: 16),
              _legendDot('Predicted (Next 6M)', AppTheme.aiPurple, true),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 210,
            child: LineChart(
              LineChartData(
                minY: 0,
                maxY: safeMaxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: AppTheme.borderColor, strokeWidth: 1),
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      getTitlesWidget: (val, _) => Text(
                        _showRevenue
                            ? '₹${NumberFormat.compact().format(val)}'
                            : NumberFormat.compact().format(val),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 1,
                      getTitlesWidget: (val, _) {
                        final idx = val.toInt();
                        if (idx < 0 || idx >= allLabels.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            allLabels[idx],
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: idx < last.length
                                  ? AppTheme.textSecondary
                                  : AppTheme.aiPurple,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  if (actualSpots.isNotEmpty)
                    LineChartBarData(
                      spots: actualSpots,
                      isCurved: true,
                      color: AppTheme.primaryBlue,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.primaryBlue.withValues(alpha: 0.12),
                      ),
                    ),
                  if (predictedSpots.isNotEmpty)
                    LineChartBarData(
                      spots: predictedSpots,
                      isCurved: true,
                      color: AppTheme.aiPurple,
                      barWidth: 3,
                      dashArray: const [6, 4],
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppTheme.aiPurple.withValues(alpha: 0.10),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(String label, Color color, bool dashed) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 4,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildLastSixMonthsSection(ProductSixMonthReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Last 6 Months Performance',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.deepNavy,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: AppTheme.cardDecoration(radius: 16),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: report.last6Months.length,
            separatorBuilder: (_, __) =>
                const Divider(height: 1, color: AppTheme.borderColor),
            itemBuilder: (_, i) {
              final m = report.last6Months[i];
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        m.label,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${_numberFormat.format(m.units)} units',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        _currencyFormat.format(m.revenue),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.successGreen,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${m.returnRate.toStringAsFixed(1)}% ret',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.errorRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNextSixMonthsSection(ProductSixMonthReport report) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Next 6 Months Sales Prediction',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppTheme.deepNavy,
          ),
        ),
        const SizedBox(height: 10),
        if (report.next6MonthsPrediction.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration(radius: 16),
            child: const Text(
              'Forecast unavailable for this SKU.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 13),
            ),
          )
        else
          Container(
            decoration: AppTheme.cardDecoration(radius: 16),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: report.next6MonthsPrediction.length,
              separatorBuilder: (_, __) =>
                  const Divider(height: 1, color: AppTheme.borderColor),
              itemBuilder: (_, i) {
                final m = report.next6MonthsPrediction[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          m.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_numberFormat.format(m.predictedUnits)} units',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.aiPurple,
                              ),
                            ),
                            if (m.confidenceLow != null &&
                                m.confidenceHigh != null)
                              Text(
                                'Range: ${m.confidenceLow}–${m.confidenceHigh}',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          _currencyFormat.format(m.predictedRevenue),
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
