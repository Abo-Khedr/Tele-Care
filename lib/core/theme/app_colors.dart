import 'package:flutter/material.dart';

class AppColors {
  // --- Modern Medical Palette (Clean & Airy) ---
  
  static const Color primary = Color(0xFF246BFD); 
  static const Color primaryLight = Color(0xFFE9F0FF); 
  static const Color primaryDark = Color(0xFF1A4FB5); 
  
  static const Color secondary = Color(0xFF00BFA5); 
  static const Color secondaryLight = Color(0xFFE0F7F4); 
  
  static const Color background = Color(0xFFF8F9FE); 
  static const Color scaffoldBackground = Color(0xFFF8F9FE); 
  static const Color surface = Color(0xFFFFFFFF);
  
  static const Color textPrimary = Color(0xFF101214);   
  static const Color textSecondary = Color(0xFF5E6166); 
  static const Color textHint = Color(0xFFA1A5AB);
  static const Color textOnPrimary = Colors.white;
  
  // --- Missing fields restoration ---
  static const Color textLight = Color(0xFFA1A5AB);
  static const Color grey100 = Color(0xFFF8F9FE);   
  static const Color bgLight = Color(0xFFF8F9FE); 
  static const Color bgDark = Color(0xFF101214);
  static const Color surface60 = Color(0x99FFFFFF);
  
  static Color get surface54 => surface.withValues(alpha: 0.54);
  static Color get surface70 => surface.withValues(alpha: 0.70);
  static Color get textPrimary54 => textPrimary.withValues(alpha: 0.54);
  
  static List<BoxShadow> shadowOf(BuildContext context) => softShadow;
  
  // Specialty Colors
  static const Color cardiology = Color(0xFFFF5252); 
  static const Color dentistry = Color(0xFF2196F3); 
  static const Color pediatrics = Color(0xFFFFC107); 
  static const Color orthopedics = Color(0xFF4CAF50); 
  static const Color ophthalmology = Color(0xFF8B5CF6); 
  static const Color dermatology = Color(0xFFF97316); 
  static const Color generalMedicine = Color(0xFF246BFD); 
  static const Color neurology = Color(0xFF6D28D9); 
  static const Color gynecology = Color(0xFFEC4899); 
  
  // Status Colors
  static const Color error = Color(0xFFFF4D4F); 
  static const Color warning = Color(0xFFFAAD14); 
  static const Color success = Color(0xFF52C41A); 
  static const Color info = Color(0xFF1890FF); 
  
  static const Color border = Color(0xFFEDF1F7);
  static const Color shadow = Color(0x0F000000); 

  // --- Context-aware Helpers (Restored) ---
  static Color backgroundOf(BuildContext context) => background;
  static Color surfaceOf(BuildContext context) => surface;
  static Color textPrimaryOf(BuildContext context) => textPrimary;
  static Color textSecondaryOf(BuildContext context) => textSecondary;
  static Color textLightOf(BuildContext context) => textLight;
  static Color borderOf(BuildContext context) => border;
  static List<BoxShadow> cardShadowOf(BuildContext context) => cardShadow;

  // Modern Shadows
  static List<BoxShadow> softShadow = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.04),
      blurRadius: 20,
      offset: const Offset(0, 10),
    ),
  ];

  static List<BoxShadow> cardShadow = [
    BoxShadow(
      color: primary.withValues(alpha: 0.05),
      blurRadius: 15,
      offset: const Offset(0, 8),
    ),
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, Color(0xFF538DFF)],
  );
  
  static const LinearGradient headerGradient = primaryGradient;
}
