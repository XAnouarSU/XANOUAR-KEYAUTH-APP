import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'glass_panel.dart';

/// Metric card matching .metric-card.
class StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String footnote;
  final Color accentColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.footnote,
    this.accentColor = AppColors.accentBright,
  });

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.08),
              border: Border.all(color: accentColor.withOpacity(0.16)),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 15, color: accentColor),
          ),
          const SizedBox(height: 12),
          Text(label.toUpperCase(), style: AppTypography.monoTiny),
          const SizedBox(height: 3),
          Text(value, style: AppTypography.metricValue),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.circle, size: 5, color: accentColor),
              const SizedBox(width: 4),
              Expanded(
                  child: Text(footnote,
                      style: AppTypography.tiny,
                      overflow: TextOverflow.ellipsis)),
            ],
          ),
        ],
      ),
    );
  }
}
