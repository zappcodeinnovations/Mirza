import 'package:flutter/material.dart';

import '../../../core/app_icons.dart';
import '../../../core/app_theme.dart';
import '../../../controllers/dashboard_controller.dart';
import '../../../views/search/search_view.dart';
import 'dashboard_filter_widgets.dart';

class DashboardAppBar extends StatelessWidget implements PreferredSizeWidget {
  final DashboardController controller;

  const DashboardAppBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppTheme.cardSurface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 4,
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Divider(height: 1, thickness: 1, color: AppTheme.borderColor),
      ),
      leadingWidth: 62,
      leading: Padding(
        padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
        child: GestureDetector(
          onTap: () {
            Scaffold.of(context).openDrawer();
          },
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.25),
                  width: 1.5,
                ),
              ),
              child: const CircleAvatar(
                radius: 17,
                backgroundColor: AppTheme.softBlueBg,
                child: Icon(
                  AppIcons.person,
                  color: AppTheme.primaryBlue,
                  size: 19,
                ),
              ),
            ),
          ),
        ),
      ),

      /// =========================
      /// CENTER LOGO
      /// =========================
      title: RichText(
        text: const TextSpan(
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppTheme.deepNavy,
            letterSpacing: -0.3,
          ),
          children: [
            TextSpan(text: 'Demand '),
            TextSpan(
              text: 'AI',
              style: TextStyle(
                color: AppTheme.primaryBlue,
              ),
            ),
          ],
        ),
      ),

      actions: [
        /// NOTIFICATIONS
        _AppBarIconPill(
          onTap: () {
            Navigator.pushNamed(context, '/notifications');
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(
                AppIcons.notifications,
                color: AppTheme.textPrimary,
                size: 20,
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppTheme.errorRed,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),

        /// SEARCH BUTTON
        _AppBarIconPill(
          tooltip: "Search",
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const SearchView(),
              ),
            );
          },
          child: const Icon(
            Icons.search_rounded,
            color: AppTheme.textPrimary,
            size: 20,
          ),
        ),
        const SizedBox(width: 8),

        /// FILTER BUTTON
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: _AppBarIconPill(
            tooltip: "Filter Dashboard",
            tintColor: AppTheme.softBlueBg,
            borderColor: AppTheme.primaryBlue.withValues(alpha: 0.2),
            onTap: () {
              showDashboardFilterBottomSheet(context, controller);
            },
            child: const Icon(
              AppIcons.filter,
              color: AppTheme.primaryBlue,
              size: 19,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}

class _AppBarIconPill extends StatelessWidget {
  const _AppBarIconPill({
    required this.onTap,
    required this.child,
    this.tooltip,
    this.tintColor,
    this.borderColor,
  });

  final VoidCallback onTap;
  final Widget child;
  final String? tooltip;
  final Color? tintColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final button = Material(
      color: tintColor ?? AppTheme.subtleSurface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor ?? AppTheme.borderColor,
            ),
          ),
          alignment: Alignment.center,
          child: child,
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
