import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Glass panel matching .glass-panel from globals.css.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? borderColor;

  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xC7141418), Color(0xD60D0D10)],
        ),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: borderColor ?? AppColors.line),
        boxShadow: const [
          BoxShadow(
              color: Color(0x40000000), blurRadius: 50, offset: Offset(0, 16)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(17),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
