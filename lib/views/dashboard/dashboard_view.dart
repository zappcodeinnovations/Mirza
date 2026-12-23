import 'package:flutter/material.dart';
import 'package:mirzza/views/dashboard/widgets/dashboard_appbar.dart';
import 'package:mirzza/views/dashboard/widgets/dashboard_drawer.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../controllers/dashboard_controller.dart';
import '../../controllers/data_import_controller.dart';
import '../../core/app_icons.dart';
import '../../core/app_theme.dart';
import 'widgets/dashboard_chart_widgets.dart';
import 'widgets/dashboard_filter_widgets.dart';
import 'widgets/dashboard_summary_widgets.dart';
import 'widgets/data_import_prompt_dialog.dart';
import 'widgets/import_status_banner.dart';
import '../chat/widgets/floating_chat_bot.dart';

import 'package:lottie/lottie.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  bool _popupCheckScheduled = false;

  void _maybeCheckImportPopup(DashboardController dashboardCtrl) {
    if (_popupCheckScheduled || dashboardCtrl.isLoading) return;
    _popupCheckScheduled = true;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      DataImportController? importCtrl;
      try {
        importCtrl = context.read<DataImportController>();
      } catch (_) {
        return;
      }

      importCtrl.setOnJobCompleted(
        () => dashboardCtrl.fetchMetrics(showLoadingIndicator: false),
      );

      final kpis = dashboardCtrl.dashboardData?.kpis;
      final hasExistingData =
          kpis != null && (kpis.grossUnits > 0 || kpis.totalOrders > 0);

      final shouldShow = await importCtrl.checkShouldShowImportPopup(
        hasExistingDashboardData: hasExistingData,
      );
      if (shouldShow && mounted) {
        await showDataImportDialog(context, isFirstTimePrompt: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<DashboardController>(context);
    _maybeCheckImportPopup(controller);
    final theme = Theme.of(context);
    final currencyFormatter = NumberFormat.currency(
      symbol: '₹',
      decimalDigits: 2,
    );
    final numberFormatter = NumberFormat.decimalPattern();

    return Scaffold(
      drawer: const DashboardDrawer(),
      appBar: DashboardAppBar(controller: controller),
      body: Stack(
        children: [
          (controller.isLoading || controller.dashboardData?.kpis == null)
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Lottie.asset(
                        'assets/lottie/analytics_2.json',
                        width: 250,
                        height: 250,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                           return const CircularProgressIndicator(
                             valueColor: AlwaysStoppedAnimation<Color>(
                               AppTheme.neonBlue,
                             ),
                           );
                        }
                      ),
                     
                    ],
                  ),
                )
              : controller.errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        AppIcons.cloudOff,
                        size: 50,
                        color: AppTheme.neonPink,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        controller.errorMessage!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withOpacity(0.72),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed: () => controller.initializeDashboard(),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () =>
                      controller.fetchMetrics(showLoadingIndicator: true),
                  color: AppTheme.neonBlue,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(18, 16, 18, 92),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        /// BACKGROUND IMPORT / SYNC BANNER
                        const ImportStatusBanner(),

                        /// ACTIVE FILTERS
                        DashboardActiveFiltersRow(controller: controller),

                        const SizedBox(height: 16),

                        /// KPI SECTION
                        DashboardKpiSection(
                          controller: controller,
                          currencyFormatter: currencyFormatter,
                          numberFormatter: numberFormatter,
                        ),

                        const SizedBox(height: 24),

                        /// AUTO INSIGHTS
                        DashboardInsightsSlider(controller: controller),

                        const SizedBox(height: 24),

                        /// TOP PRODUCTS
                        DashboardTopProductsSection(
                          controller: controller,
                          currencyFormatter: currencyFormatter,
                          numberFormatter: numberFormatter,
                        ),

                        const SizedBox(height: 24),

                        /// STYLE MIX
                        DashboardDonutChartSection(
                          title: "Best Selling Product Styles",
                          labels:
                              controller.dashboardData?.styleMix?.labels ?? [],
                          values:
                              controller.dashboardData?.styleMix?.values ?? [],
                        ),

                        const SizedBox(height: 24),

                        /// COLOR MIX
                        DashboardDonutChartSection(
                          title: "Popular Product Colors",
                          labels:
                              controller.dashboardData?.colorMix?.labels ?? [],
                          values:
                              controller.dashboardData?.colorMix?.values ?? [],
                        ),

                        const SizedBox(height: 24),

                        /// MATERIAL MIX
                        DashboardDonutChartSection(
                          title: "Sales by Material",
                          labels:
                              controller.dashboardData?.materialMix?.labels ??
                              [],
                          values:
                              controller.dashboardData?.materialMix?.values ??
                              [],
                        ),

                        const SizedBox(height: 24),

                        /// RETURN ANALYSIS
                        DashboardReturnAnalysisChart(controller: controller),

                        const SizedBox(height: 24),

                        /// SEASONAL GRAPH
                        DashboardSeasonalChart(controller: controller),

                        const SizedBox(height: 24),

                        /// CITY GRAPH
                        DashboardCityWiseChart(controller: controller),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
          const Positioned.fill(
            child: IgnorePointer(ignoring: true, child: SizedBox.shrink()),
          ),
          const FloatingChatBot(),
        ],
      ),
    );
  }
}
