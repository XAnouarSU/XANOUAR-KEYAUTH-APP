import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Section header matching .card-title-row.
class SectionHeader extends StatelessWidget {
  final IconData icon;
  final String eyebrow;
  final String title;
  final String? detail;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.icon,
    required this.eyebrow,
    required this.title,
    this.detail,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: AppColors.accent.withOpacity(0.06),
            border: Border.all(color: AppColors.accent.withOpacity(0.17)),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 15, color: AppColors.accentBright),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(eyebrow.toUpperCase(), style: AppTypography.monoTiny),
              const SizedBox(height: 4),
              Text(title,
                  style: AppTypography.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text)),
              if (detail != null) ...[
                const SizedBox(height: 3),
                Text(detail!, style: AppTypography.tiny),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}
