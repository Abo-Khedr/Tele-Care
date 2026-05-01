extension StringArabicSupport on String {
  /// Converts Arabic numerals (٠-٩) to English numerals (0-9).
  String normalizeArabic() {
    return replaceAll('٠', '0')
        .replaceAll('١', '1')
        .replaceAll('٢', '2')
        .replaceAll('٣', '3')
        .replaceAll('٤', '4')
        .replaceAll('٥', '5')
        .replaceAll('٦', '6')
        .replaceAll('٧', '7')
        .replaceAll('٨', '8')
        .replaceAll('٩', '9');
  }

  /// Safely parses a string to a double, handling Arabic numerals.
  double toDoubleSafe() {
    return double.tryParse(normalizeArabic()) ?? 0.0;
  }
}

