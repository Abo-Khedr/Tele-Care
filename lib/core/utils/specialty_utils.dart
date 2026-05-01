import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../theme/app_colors.dart';
import '../localization/app_localizations.dart';

class SpecialtyUtils {
  static IconData getIcon(String spec) {
    final s = spec.toLowerCase();
    
    if (s.contains('cardiology') || s.contains('heart') || s.contains('قلب')) {
      return Iconsax.heart;
    }
    if (s.contains('dent') || s.contains('أسنان')) {
      return Iconsax.hospital; // Fallback for dent if no better icon
    }
    if (s.contains('pediatr') || s.contains('أطفال') || s.contains('child')) {
      return Iconsax.user_tag; // Or similar
    }
    if (s.contains('ortho') || s.contains('عظام') || s.contains('bone')) {
      return Iconsax.man;
    }
    if (s.contains('ophthal') || s.contains('eye') || s.contains('عيون')) {
      return Iconsax.eye;
    }
    if (s.contains('derm') || s.contains('جلد') || s.contains('skin')) {
      return Iconsax.mask;
    }
    if (s.contains('internal') || s.contains('باطن')) {
      return Iconsax.monitor_mobbile;
    }
    if (s.contains('neuro') || s.contains('مخ') || s.contains('أعصاب')) {
      return Iconsax.cpu_charge;
    }
    if (s.contains('obstet') || s.contains('نساء') || s.contains('توليد')) {
      return Iconsax.woman;
    }
    
    return Iconsax.health;
  }

  static Color getColor(String name) {
    final s = name.toLowerCase();
    if (s.contains('cardiology') || s.contains('heart') || s.contains('قلب')) {
      return AppColors.cardiology;
    }
    if (s.contains('dent') || s.contains('أسنان')) {
      return AppColors.dentistry;
    }
    if (s.contains('pediatr') || s.contains('أطفال') || s.contains('child')) {
      return AppColors.pediatrics;
    }
    if (s.contains('ortho') || s.contains('عظام') || s.contains('bone')) {
      return AppColors.orthopedics;
    }
    if (s.contains('ophthal') || s.contains('eye') || s.contains('عيون')) {
      return AppColors.ophthalmology;
    }
    if (s.contains('derm') || s.contains('جلد') || s.contains('skin')) {
      return AppColors.dermatology;
    }
    if (s.contains('internal') || s.contains('باطن')) {
      return AppColors.generalMedicine;
    }
    if (s.contains('neuro') || s.contains('مخ') || s.contains('أعصاب')) {
      return AppColors.neurology;
    }
    if (s.contains('obstet') || s.contains('نساء') || s.contains('توليد')) {
      return AppColors.gynecology;
    }
    return AppColors.primary;
  }

  static String getLocalizedName(BuildContext context, String name) {
    return context.trSpecialty(name);
  }

  static List<String> get defaultSpecialties => [
    'Cardiology',
    'Dentistry',
    'Pediatrics',
    'Orthopedics',
    'Ophthalmology',
    'Dermatology',
    'Internal Medicine',
    'Neurology',
    'Gynecology'
  ];
}
