import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_typography.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    OutlineInputBorder border(Color c) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c));
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const ColorScheme.dark(
          primary: AppColors.accent,
          secondary: AppColors.accentBright,
          surface: AppColors.surfaceSolid,
          error: AppColors.statusExpired,
          onPrimary: Colors.white,
          onSurface: AppColors.text),
      textTheme: base.textTheme.apply(
          fontFamily: AppTypography.sansFamily,
          bodyColor: AppColors.text,
          displayColor: AppColors.text),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.bg2,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 11, vertical: 13),
          border: border(AppColors.borderInput),
          enabledBorder: border(AppColors.borderInput),
          focusedBorder: border(AppColors.accent),
          labelStyle: AppTypography.tiny,
          hintStyle: AppTypography.tiny.copyWith(color: AppColors.muted2)),
      snackBarTheme: SnackBarThemeData(
          backgroundColor: AppColors.surfaceSolid,
          contentTextStyle: AppTypography.body,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: const BorderSide(color: AppColors.lineBright))),
      bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: AppColors.surfaceSolid,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(17)))),
    );
  }
}
