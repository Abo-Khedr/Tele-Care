
class NumberUtils {
  /// Converts English digits (0-9) to Arabic digits (٠-٩)
  static String toArabicDigits(String input) {
    const englishDigits = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

    String output = input;
    for (int i = 0; i < englishDigits.length; i++) {
      output = output.replaceAll(englishDigits[i], arabicDigits[i]);
    }
    return output;
  }

  /// Formats a number/string based on the locale
  static String format(dynamic value, String locale) {
    final String stringValue = value.toString();
    if (locale == 'ar') {
      return toArabicDigits(stringValue);
    }
    return stringValue;
  }
}

extension NumberTranslation on String {
  String trNumber(String locale) {
    if (locale == 'ar') {
      return NumberUtils.toArabicDigits(this);
    }
    return this;
  }
}
