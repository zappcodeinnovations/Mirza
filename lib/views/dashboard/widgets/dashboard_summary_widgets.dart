import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:intl/intl.dart';

import '../../../controllers/dashboard_controller.dart';
import '../../../core/app_icons.dart';
import '../../../core/app_theme.dart';
import '../../products/top_product_performance_view.dart';

class DashboardKpiSection extends StatelessWidget {
  const DashboardKpiSection({
    super.key,
    required this.controller,
    required this.currencyFormatter,
    required this.numberFormatter,
  });

  final DashboardController controller;
  final NumberFormat currencyFormatter;
  final NumberFormat numberFormatter;

  @override
  Widget build(BuildContext context) {
    final kpi = controller.dashboardData?.kpis;
    final theme = Theme.of(context);
    final headingColor = theme.colorScheme.onSurface;
    final bodyColor = theme.textTheme.bodyMedium?.color ?? AppTheme.neonBlue;

    if (kpi == null) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Business Summary',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontSize: 21,
            fontWeight: FontWeight.w800,
            color: AppTheme.deepNavy,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.38,
          children: [
            _DashboardKpiCard(
              title: 'Total Items Sold',
              value: numberFormatter.format(kpi.grossUnits),
              icon: AppIcons.bag,
              accentColor: AppTheme.neonOrange,
            ),
            _DashboardKpiCard(
              title: 'Total Sales Revenue',
              value: currencyFormatter.format(kpi.grossRevenue),
              icon: AppIcons.wallet,
              accentColor: AppTheme.neonGreen,
            ),
            _DashboardKpiCard(
              title: 'Avg Price Per Item',
              value: currencyFormatter.format(kpi.asp),
              icon: AppIcons.activity,
              accentColor: AppTheme.neonBlue,
            ),
            _DashboardKpiCard(
              title: 'Product Return %',
              value: '${kpi.returnRate.toStringAsFixed(1)}%',
              icon: AppIcons.refresh,
              accentColor: AppTheme.neonPink,
            ),
            if (controller.showMoreKpis) ...[
              _DashboardKpiCard(
                title: 'Stock Sold %',
                value: '${kpi.sellThrough.toStringAsFixed(1)}%',
                icon: AppIcons.activity,
                accentColor: Colors.green,
              ),
              _DashboardKpiCard(
                title: 'Stock Days Left',
                value: '${kpi.weeksCover.toStringAsFixed(1)} wks',
                icon: AppIcons.time,
                accentColor: Colors.orange,
              ),
              _DashboardKpiCard(
                title: 'Successful Sales',
                value: numberFormatter.format(kpi.netUnits),
                icon: AppIcons.inventory,
                accentColor: Colors.cyan,
              ),
              _DashboardKpiCard(
                title: 'Items Available',
                value: numberFormatter.format(kpi.activeProducts),
                icon: AppIcons.category,
                accentColor: Colors.purple,
              ),
              _DashboardKpiCard(
                title: 'Market Competitors',
                value: numberFormatter.format(kpi.competitors),
                icon: AppIcons.users,
                accentColor: Colors.red,
              ),
              _DashboardKpiCard(
                title: 'Customer Orders',
                value: numberFormatter.format(kpi.totalOrders),
                icon: AppIcons.document,
                accentColor: Colors.teal,
              ),
              _DashboardKpiCard(
                title: 'Returned Items',
                value: numberFormatter.format(kpi.netReturns),
                icon: AppIcons.swap,
                accentColor: Colors.amber,
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        Center(
          child: Material(
            color: AppTheme.softBlueBg,
            borderRadius: BorderRadius.circular(24),
            child: InkWell(
              onTap: controller.toggleMoreKpis,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      controller.showMoreKpis ? 'Show Less' : 'Show More',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      controller.showMoreKpis
                          ? AppIcons.arrowUp
                          : AppIcons.arrowDown,
                      color: AppTheme.primaryBlue,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardInsightsSlider extends StatelessWidget {
  const DashboardInsightsSlider({super.key, required this.controller});

  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final insights = controller.dashboardData?.autoInsights ?? [];
    final theme = Theme.of(context);

    if (insights.isEmpty) {
      return const SizedBox();
    }

    return CarouselSlider.builder(
      itemCount: insights.length,
      options: CarouselOptions(
        height: 114,
        autoPlay: true,
        viewportFraction: 1,
        enlargeCenterPage: false,
      ),
      itemBuilder: (context, index, realIndex) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFEFF6FF), Color(0xFFF5F3FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.primaryBlue.withValues(alpha: 0.18),
            ),
            boxShadow: AppTheme.cardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.aiPurple.withValues(alpha: 0.2),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppTheme.aiPurple,
                      size: 13,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'AI INSIGHT',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.aiPurple,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    insights[index],
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: AppTheme.deepNavy,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class DashboardTopProductsSection extends StatelessWidget {
  const DashboardTopProductsSection({
    super.key,
    required this.controller,
    required this.currencyFormatter,
    required this.numberFormatter,
  });

  final DashboardController controller;
  final NumberFormat currencyFormatter;
  final NumberFormat numberFormatter;

  @override
  Widget build(BuildContext context) {
    final products = controller.dashboardData?.topProducts ?? [];
    final theme = Theme.of(context);

    if (products.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Top 10 Products',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppTheme.deepNavy,
          ),
        ),
        const SizedBox(height: 14),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = products[index];

            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => TopProductPerformanceView(
                        product: item,
                        rank: index + 1,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: AppTheme.cardDecoration(radius: 18),
                  child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: index < 3
                          ? AppTheme.softBlueBg
                          : AppTheme.subtleSurface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '#${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: index < 3
                            ? AppTheme.primaryBlue
                            : AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.skuName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.deepNavy,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.skuCode,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.softBlueBg,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            item.brand,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppTheme.primaryBlue,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${numberFormatter.format(item.units)} units',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.deepNavy,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        currencyFormatter.format(item.revenue),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.successGreen,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${item.returnPct}% ret',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: AppTheme.errorRed,
                          fontWeight: FontWeight.w600,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 6),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppTheme.textMuted,
                    size: 20,
                  ),
                ],
              ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DashboardKpiCard extends StatelessWidget {
  const _DashboardKpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: AppTheme.cardDecoration(radius: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 17, color: accentColor),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w600,
                      fontSize: 11.5,
                      height: 1.25,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepNavy,
                letterSpacing: -0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
