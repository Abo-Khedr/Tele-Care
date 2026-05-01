class AiTriageService {
  // Knowledge Base: Mapping symptoms to specialties
  // This simulates AI reasoning by associating keywords with medical domains
  final Map<String, List<String>> _symptomMap = {
    'heart': ['Cardiology'],
    'chest pain': ['Cardiology'],
    'pressure': ['Cardiology'],
    'palpitations': ['Cardiology'],
    'قلب': ['Cardiology'],
    'صدر': ['Cardiology', 'General Medicine'],
    'نبض': ['Cardiology'],
    'ضغط': ['Cardiology'],
    
    'tooth': ['Dentistry'],
    'teeth': ['Dentistry'],
    'gum': ['Dentistry'],
    'mouth': ['Dentistry'],
    'أسنان': ['Dentistry'],
    'سنة': ['Dentistry'],
    'لثة': ['Dentistry'],
    'فم': ['Dentistry'],
    'ضرس': ['Dentistry'],
    
    'skin': ['Dermatology'],
    'rash': ['Dermatology'],
    'itch': ['Dermatology'],
    'acne': ['Dermatology'],
    'hair': ['Dermatology'],
    'جلد': ['Dermatology'],
    'حكة': ['Dermatology'],
    'حب الشباب': ['Dermatology'],
    'طفح': ['Dermatology'],
    'شعر': ['Dermatology'],
    
    'bone': ['Orthopedics'],
    'joint': ['Orthopedics'],
    'knee': ['Orthopedics'],
    'back pain': ['Orthopedics', 'Neurology'],
    'fracture': ['Orthopedics'],
    'عظام': ['Orthopedics'],
    'مفاصل': ['Orthopedics'],
    'ركبة': ['Orthopedics'],
    'ظهر': ['Orthopedics', 'Neurology'],
    'كسر': ['Orthopedics'],
    
    'child': ['Pediatrics'],
    'baby': ['Pediatrics'],
    'fever': ['Pediatrics', 'General Medicine'],
    'طفل': ['Pediatrics'],
    'رضيع': ['Pediatrics'],
    'حرارة': ['Pediatrics', 'General Medicine'],
    'سخونية': ['Pediatrics', 'General Medicine'],
    
    'eye': ['Ophthalmology'],
    'vision': ['Ophthalmology'],
    'blur': ['Ophthalmology'],
    'عين': ['Ophthalmology'],
    'نظر': ['Ophthalmology'],
    'رؤية': ['Ophthalmology'],
    'زغللة': ['Ophthalmology'],
    
    'headache': ['Neurology', 'General Medicine'],
    'dizzy': ['Neurology', 'ENT'],
    'nerves': ['Neurology'],
    'صداع': ['Neurology', 'General Medicine'],
    'دوخة': ['Neurology', 'ENT'],
    'أعصاب': ['Neurology'],
    
    'ear': ['ENT'],
    'nose': ['ENT'],
    'throat': ['ENT'],
    'flu': ['General Medicine', 'ENT'],
    'أذن': ['ENT'],
    'أنف': ['ENT'],
    'حنجرة': ['ENT'],
    'زكام': ['General Medicine', 'ENT'],
    'برد': ['General Medicine', 'ENT'],
    
    'stomach': ['Gastroenterology', 'General Medicine'],
    'digest': ['Gastroenterology'],
    'pain': ['General Medicine'],
    'معدة': ['Gastroenterology', 'General Medicine'],
    'هضم': ['Gastroenterology'],
    'ألم': ['General Medicine'],
    'بطن': ['Gastroenterology', 'General Medicine'],
  };

  // Main function to analyze user text and return recommended specialties
  List<String> analyzeSymptoms(String text) {
    final lowerText = text.toLowerCase();
    final scores = <String, int>{};

    _symptomMap.forEach((keyword, specialties) {
      if (lowerText.contains(keyword)) {
        for (var specialty in specialties) {
          scores[specialty] = (scores[specialty] ?? 0) + 1;
        }
      }
    });

    // Sort specialties by relevance score
    final sortedSpecialties = scores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Return unique specialty names
    return sortedSpecialties.map((e) => e.key).toList();
  }
}
