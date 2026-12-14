import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/reports_controller.dart';
import '../core/app_icons.dart';
import '../core/app_theme.dart';
import 'dashboard/dashboard_view.dart';
import 'products/product_list_view.dart';
import 'reports/reports_view.dart';
import 'profile/profile_view.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    DashboardView(),
    ProductListView(),
    ReportsView(),
    ProfileView(),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize Dashboard data & Reports in background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print('MainNavigationShell: initializing dashboard and reports');
      Provider.of<DashboardController>(
        context,
        listen: false,
      ).initializeDashboard();
      Provider.of<ReportsController>(context, listen: false).loadAllReports();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardSurface,
          border: const Border(
            top: BorderSide(color: AppTheme.borderColor, width: 1),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A0F172A),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          height: 68,
          backgroundColor: AppTheme.cardSurface,
          elevation: 0,
          indicatorColor: AppTheme.softBlueBg,
          selectedIndex: _currentIndex,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(AppIcons.dashboard, color: AppTheme.textMuted),
              selectedIcon: Icon(
                AppIcons.dashboardFilled,
                color: AppTheme.primaryBlue,
              ),
              label: "Dashboard",
            ),
            NavigationDestination(
              icon: Icon(AppIcons.products, color: AppTheme.textMuted),
              selectedIcon: Icon(
                AppIcons.productsFilled,
                color: AppTheme.primaryBlue,
              ),
              label: "Products",
            ),
            NavigationDestination(
              icon: Icon(AppIcons.reports, color: AppTheme.textMuted),
              selectedIcon: Icon(
                AppIcons.reportsFilled,
                color: AppTheme.primaryBlue,
              ),
              label: "Reports",
            ),
            NavigationDestination(
              icon: Icon(AppIcons.profile, color: AppTheme.textMuted),
              selectedIcon: Icon(
                AppIcons.profileFilled,
                color: AppTheme.primaryBlue,
              ),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}
