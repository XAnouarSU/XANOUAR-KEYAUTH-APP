import 'package:flutter/material.dart';
import '../config/app_routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Slide-in drawer matching the web sidebar.
class AppDrawer extends StatelessWidget {
  final String currentRoute;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.currentRoute,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.dashboard_outlined, 'Overview', AppRoutes.dashboard),
      (Icons.folder_outlined, 'Projects', AppRoutes.projects),
      (Icons.key_outlined, 'License Keys', AppRoutes.keys),
      (Icons.smartphone_outlined, 'Devices & HWIDs', AppRoutes.devices),
      (Icons.receipt_long_outlined, 'Activity', AppRoutes.logs),
      (Icons.card_giftcard_outlined, 'Free Keys', AppRoutes.freeKey),
      (Icons.settings_outlined, 'Settings', AppRoutes.settings),
    ];
    return Drawer(
      backgroundColor: AppColors.bg2,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(19),
              child: Row(
                children: [
                  Container(
                    width: 35,
                    height: 35,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSolid,
                      border: Border.all(color: const Color(0x4122D3EE)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.shield_outlined,
                        size: 17, color: AppColors.accentBright),
                  ),
                  const SizedBox(width: 11),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('XANOUAR',
                          style: AppTypography.body.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8)),
                      Text('KEYAUTH SQL',
                          style: AppTypography.monoTiny.copyWith(fontSize: 6)),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(color: AppColors.line),
            const SizedBox(height: 12),
            for (final (icon, label, route) in items)
              _NavItem(
                icon: icon,
                label: label,
                route: route,
                currentRoute: currentRoute,
              ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0E2A33), Color(0xFF0A1A20)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      border: Border.all(color: const Color(0x48155E75)),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Icon(Icons.person_outline,
                        size: 14, color: AppColors.accentBright),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Administrator',
                            style: AppTypography.tiny
                                .copyWith(color: AppColors.text, fontSize: 9)),
                        Text('ADMIN SESSION',
                            style:
                                AppTypography.monoTiny.copyWith(fontSize: 6)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout,
                        size: 16, color: AppColors.muted2),
                    onPressed: onLogout,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String route;
  final String currentRoute;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.route,
    required this.currentRoute,
  });

  @override
  Widget build(BuildContext context) {
    final active = currentRoute == route;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).pop();
            if (!active) Navigator.of(context).pushReplacementNamed(route);
          },
          borderRadius: BorderRadius.circular(9),
          child: Container(
            height: 39,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.accent.withOpacity(0.06)
                  : Colors.transparent,
              border: Border.all(
                  color: active ? const Color(0x2722D3EE) : Colors.transparent),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Icon(icon,
                    size: 17,
                    color: active ? AppColors.accentBright : AppColors.muted2),
                const SizedBox(width: 10),
                Text(label,
                    style: AppTypography.tiny.copyWith(
                        fontSize: 10,
                        color: active
                            ? const Color(0xFFECFEFF)
                            : AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
