import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// AppTextStyles is responsible for all typography in the application.
/// It uses the 'Cairo' font from Google Fonts which is excellent for Arabic readability.
/// Font sizes have been adjusted to be sleek and professional.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _base => GoogleFonts.cairo(color: AppColors.textPrimary);

  // --- Display Text Styles ---
  static TextStyle get displayLarge  => _base.copyWith(fontSize: 20, fontWeight: FontWeight.w800, height: 1.1);
  static TextStyle get displayMedium => _base.copyWith(fontSize: 18, fontWeight: FontWeight.w700, height: 1.1);
  static TextStyle get displaySmall  => _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700, height: 1.1);

  // --- Headlines ---
  static TextStyle get headlineLarge  => _base.copyWith(fontSize: 14, fontWeight: FontWeight.w700);
  static TextStyle get headlineMedium => _base.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
  static TextStyle get headlineSmall  => _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600);

  // --- Titles ---
  static TextStyle get titleLarge  => _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600);
  static TextStyle get titleMedium => _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500);
  static TextStyle get titleSmall  => _base.copyWith(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary);

  // --- Body Text ---
  static TextStyle get bodyLarge  => _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, height: 1.3);
  static TextStyle get bodyMedium => _base.copyWith(fontSize: 11, fontWeight: FontWeight.w400, height: 1.3);
  static TextStyle get bodySmall  => _base.copyWith(fontSize: 9, fontWeight: FontWeight.w400, color: AppColors.textSecondary, height: 1.2);

  // --- Labels ---
  static TextStyle get labelLarge  => _base.copyWith(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.1);
  static TextStyle get labelMedium => _base.copyWith(fontSize: 10, fontWeight: FontWeight.w500, color: AppColors.textSecondary);
  static TextStyle get labelSmall  => _base.copyWith(fontSize: 8, fontWeight: FontWeight.w400, color: AppColors.textHint);

  // --- Special UI Elements ---
  static TextStyle get buttonText  => _base.copyWith(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textOnPrimary);
  static TextStyle get buttonLarge => _base.copyWith(fontSize: 13, fontWeight: FontWeight.w700);
  static TextStyle get captionText => _base.copyWith(fontSize: 8, fontWeight: FontWeight.w400, color: AppColors.textHint);
  static TextStyle get priceText   => _base.copyWith(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary);
  static TextStyle get badgeText   => _base.copyWith(fontSize: 8, fontWeight: FontWeight.w600, color: AppColors.textOnPrimary);
  static TextStyle get errorText   => _base.copyWith(fontSize: 9, fontWeight: FontWeight.w400, color: AppColors.error);

  // --- Legacy Mappings ---
  static TextStyle get h2 => displayMedium;
  static TextStyle get h3 => displaySmall;
  static TextStyle get h4 => headlineLarge;
}
