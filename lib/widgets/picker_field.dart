import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Dropdown-style field (popup menu) matching the dashboard inputs.
class PickerField<T> extends StatelessWidget {
  final String? label;
  final String valueLabel;
  final List<({T value, String label})> options;
  final ValueChanged<T> onSelected;

  const PickerField({
    super.key,
    this.label,
    required this.valueLabel,
    required this.options,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(label!, style: AppTypography.tiny.copyWith(color: AppColors.text)),
          const SizedBox(height: 7),
        ],
        PopupMenuButton<T>(
          color: AppColors.surfaceSolid,
          onSelected: onSelected,
          itemBuilder: (_) => [
            for (final o in options)
              PopupMenuItem<T>(
                value: o.value,
                child: Text(o.label,
                    style: AppTypography.body.copyWith(fontSize: 12)),
              ),
          ],
          child: Container(
            height: 45,
            padding: const EdgeInsets.symmetric(horizontal: 11),
            decoration: BoxDecoration(
              color: AppColors.bg2,
              border: Border.all(color: AppColors.borderInput),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(valueLabel,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body
                          .copyWith(fontSize: 11, color: Colors.white)),
                ),
                const Icon(Icons.arrow_drop_down, color: AppColors.muted2),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
