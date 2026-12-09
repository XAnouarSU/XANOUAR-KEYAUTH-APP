import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Status pill matching .status-pill variants from globals.css.
class StatusBadge extends StatelessWidget {
  final String status; // active | expired | revoked | banned | pending | claimed
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (border, bg, fg) = switch (status.toLowerCase()) {
      'active' || 'claimed' || 'ok' || 'success' => (
          const Color(0x2D59C98A),
          const Color(0x0C59C98A),
          AppColors.statusActive
        ),
      'expired' || 'pending' => (
          const Color(0x32D4A559),
          const Color(0x0DD4A559),
          AppColors.statusExpired
        ),
      'revoked' => (
          const Color(0x2922D3EE),
          const Color(0x0C22D3EE),
          AppColors.statusRevoked
        ),
      'banned' => (
          const Color(0x3AB58BE2),
          const Color(0x0DB58BE2),
          AppColors.statusBanned
        ),
      _ => (AppColors.line, AppColors.bg2, AppColors.muted),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: border),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(status.toUpperCase(),
              style: AppTypography.monoTiny.copyWith(color: fg, fontSize: 7)),
        ],
      ),
    );
  }
}
