/// Centralized specialty deduplication utility.
/// Eliminates duplicate/variant specialties from Firestore data.
class SpecialtyDedup {
  SpecialtyDedup._();

  /// Deduplicates a list of specialty strings by normalizing
  /// and merging known Firestore variations.
  static List<String> deduplicate(List<String> specialties) {
    final seen = <String>{};
    return specialties.where((s) {
      final normalized = s.toLowerCase().trim();
      final key = normalized
          .replaceAll(RegExp(r'[\s\-_]'), '')
          .replaceAll('and', '')
          .replaceAll('وال', '')
          .replaceAll('surgery', '')
          .replaceAll('جراحة', '')
          .replaceAll('طب', '')
          .replaceAll('vascular', '')
          .replaceAll('الأوعية', '');

      // Manual merges for common Firestore variations
      String finalKey = key;
      if (key.contains('cardio') || key.contains('heart') || key.contains('قلب')) finalKey = 'cardio';
      if (key.contains('dent') || key.contains('اسنان') || key.contains('أسنان')) finalKey = 'dent';
      if (key.contains('pediatr') || key.contains('اطفال') || key.contains('أطفال')) finalKey = 'pediatr';
      if (key.contains('derm') || key.contains('جلد')) finalKey = 'derm';
      if (key.contains('ortho') || key.contains('عظام')) finalKey = 'ortho';
      if (key.contains('neuro') || key.contains('مخ') || key.contains('أعصاب')) finalKey = 'neuro';
      if (key.contains('obstet') || key.contains('نساء') || key.contains('توليد')) finalKey = 'obstet';
      if (key.contains('ophthal') || key.contains('عيون')) finalKey = 'ophthal';
      if (key.contains('باطن') || key.contains('internal')) finalKey = 'internal';
      if (key.contains('urol') || key.contains('مسالك')) finalKey = 'urol';

      return seen.add(finalKey);
    }).toList();
  }
}
