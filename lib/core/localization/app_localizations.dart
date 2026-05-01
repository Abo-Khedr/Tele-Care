import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart' as easy;

/// A bridge class to maintain compatibility with existing context.tr() calls
/// while using easy_localization as the engine.
class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return AppLocalizations(easy.EasyLocalization.of(context)!.locale);
  }

  /// Translate a key using easy_localization
  String translate(String key, {List<String>? args}) {
    return easy.tr(key, args: args);
  }

  /// Specialized translation for medical specialties
  String translateSpecialty(String? specialty) {
    if (specialty == null || specialty.isEmpty) return easy.tr('general');
    final key = specialty.toLowerCase().replaceAll(' ', '_');
    final translated = easy.tr(key);
    
    // If not found, return the original
    return translated == key ? specialty : translated;
  }
}

/// Extension to provide easy access to translations via BuildContext
extension AppLocalizationsExtension on BuildContext {
  /// Localized string for medical specialty
  String trSpecialty(String? specialty) {
    if (specialty == null || specialty.isEmpty) return easy.tr('general');
    final key = specialty.toLowerCase().replaceAll(' ', '_');
    final translated = easy.tr(key);
    return translated == key ? specialty : translated;
  }
}
