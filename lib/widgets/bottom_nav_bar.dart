import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Bottom navigation matching the dashboard sections.
class BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const items = [
    (Icons.dashboard_outlined, Icons.dashboard, 'Overview'),
    (Icons.folder_outlined, Icons.folder, 'Projects'),
    (Icons.key_outlined, Icons.key, 'Keys'),
    (Icons.smartphone_outlined, Icons.smartphone, 'Devices'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Logs'),
  ];

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      backgroundColor: AppColors.bg2,
      indicatorColor: AppColors.accent.withOpacity(0.12),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
      ),
      destinations: [
        for (final (outline, filled, label) in items)
          NavigationDestination(
            icon: Icon(outline, size: 20, color: AppColors.muted2),
            selectedIcon: Icon(filled, size: 20, color: AppColors.accentBright),
            label: label,
          ),
      ],
    );
  }
}
