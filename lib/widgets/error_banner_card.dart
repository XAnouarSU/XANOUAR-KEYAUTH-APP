import 'package:flutter/material.dart';
import '../core/errors/api_exception.dart';
import '../core/errors/error_mapper.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Error banner for API failures, with optional retry.
class ErrorBannerCard extends StatelessWidget {
  final ApiException error;
  final VoidCallback? onRetry;
  final VoidCallback? onDismiss;

  const ErrorBannerCard({
    super.key,
    required this.error,
    this.onRetry,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final title = switch (error.type) {
      ApiErrorType.rateLimited => 'RATE LIMITED',
      ApiErrorType.unauthorized => 'UNAUTHORIZED',
      ApiErrorType.network => 'NETWORK',
      ApiErrorType.locked => 'PANEL LOCKED',
      _ => 'ERROR',
    };
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppColors.amber.withOpacity(0.05),
        border: Border.all(color: AppColors.amber.withOpacity(0.18)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded,
              size: 15, color: AppColors.amber),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:
                        AppTypography.monoTiny.copyWith(color: AppColors.amber)),
                const SizedBox(height: 3),
                Text(ErrorMapper.messageFor(error),
                    style: AppTypography.tiny.copyWith(height: 1.6)),
              ],
            ),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('RETRY')),
          if (onDismiss != null)
            IconButton(
              icon: const Icon(Icons.close, size: 16, color: AppColors.muted2),
              onPressed: onDismiss,
            ),
        ],
      ),
    );
  }
}
