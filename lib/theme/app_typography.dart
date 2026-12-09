import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTypography {
  AppTypography._();

  static const String sansFamily = 'Manrope';
  static const String monoFamily = 'DM Mono';

  static const TextStyle h1 = TextStyle(
      fontFamily: sansFamily, fontSize: 25, fontWeight: FontWeight.w800,
      letterSpacing: -1.1, color: AppColors.text);

  static const TextStyle h2 = TextStyle(
      fontFamily: sansFamily, fontSize: 22, fontWeight: FontWeight.w800,
      letterSpacing: -0.8, color: AppColors.text);

  static const TextStyle body = TextStyle(
      fontFamily: sansFamily, fontSize: 14, fontWeight: FontWeight.w500,
      color: AppColors.text);

  static const TextStyle muted = TextStyle(
      fontFamily: sansFamily, fontSize: 12, fontWeight: FontWeight.w500,
      color: AppColors.muted);

  static const TextStyle tiny = TextStyle(
      fontFamily: sansFamily, fontSize: 11, fontWeight: FontWeight.w600,
      color: AppColors.muted);

  static const TextStyle monoTiny = TextStyle(
      fontFamily: monoFamily, fontSize: 12, fontWeight: FontWeight.w500,
      letterSpacing: 1.0, color: AppColors.muted2);

  static const TextStyle metricValue = TextStyle(
      fontFamily: sansFamily, fontSize: 26, fontWeight: FontWeight.w800,
      letterSpacing: -1.0, color: AppColors.text,
      fontFeatures: [FontFeature.tabularFigures()]);

  static const TextStyle button = TextStyle(
      fontFamily: sansFamily, fontSize: 11, fontWeight: FontWeight.w800,
      letterSpacing: 0.2, color: Colors.white);
}
