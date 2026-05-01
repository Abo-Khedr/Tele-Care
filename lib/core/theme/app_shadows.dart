import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get sm => [
    BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.04), blurRadius: 4, offset: const Offset(0, 2)),
  ];

  static List<BoxShadow> get md => [
    BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.08), blurRadius: 8, offset: const Offset(0, 4)),
  ];

  static List<BoxShadow> get lg => [
    BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 8)),
  ];

  static List<BoxShadow> get primary => [
    BoxShadow(color: AppColors.primary.withValues(alpha: 0.25), blurRadius: 12, offset: const Offset(0, 6)),
  ];

  static List<BoxShadow> get card => [
    BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.06), blurRadius: 10, offset: const Offset(0, 4)),
    BoxShadow(color: AppColors.textPrimary.withValues(alpha: 0.02), blurRadius: 2, offset: const Offset(0, 1)),
  ];

  static List<BoxShadow> get elevated => [
    BoxShadow(
      color: AppColors.textPrimary.withValues(alpha: 0.1),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];
}
