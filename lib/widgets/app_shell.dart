import 'package:flutter/material.dart';
import '../app.dart';
import '../config/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_drawer.dart';
import 'bottom_nav_bar.dart';

/// Common scaffold: app bar, drawer, bottom navigation.
class AppShell extends StatelessWidget {
  final String route;
  final String title;
  final Widget body;
  final Widget? floatingActionButton;
  final List<Widget>? actions;

  const AppShell({
    super.key,
    required this.route,
    required this.title,
    required this.body,
    this.floatingActionButton,
    this.actions,
  });

  static const _navRoutes = [
    AppRoutes.dashboard,
    AppRoutes.projects,
    AppRoutes.keys,
    AppRoutes.devices,
    AppRoutes.logs,
  ];

  @override
  Widget build(BuildContext context) {
    final navIndex = _navRoutes.indexOf(route);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(title, style: AppTypography.h2.copyWith(fontSize: 17)),
        actions: actions,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.line),
        ),
      ),
      drawer: AppDrawer(
        currentRoute: route,
        onLogout: () => AppServices.signOut(context),
      ),
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: navIndex >= 0
          ? BottomNavBar(
              currentIndex: navIndex,
              onTap: (i) {
                if (i != navIndex) {
                  Navigator.of(context).pushReplacementNamed(_navRoutes[i]);
                }
              },
            )
          : null,
    );
  }
}
