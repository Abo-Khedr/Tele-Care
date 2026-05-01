import 'dart:convert';
import 'dart:io';

void main() async {
  final arPath = 'assets/translations/ar.json';
  final enPath = 'assets/translations/en.json';

  final arFile = File(arPath);
  final enFile = File(enPath);

  final Map<String, dynamic> arJson = jsonDecode(await arFile.readAsString());
  final Map<String, dynamic> enJson = jsonDecode(await enFile.readAsString());

  final arSpecialties = {
    'cardiology': 'أمراض القلب',
    'dentistry': 'طب الأسنان',
    'pediatrics': 'طب الأطفال',
    'orthopedics': 'جراحة العظام',
    'ophthalmology': 'طب العيون',
    'dermatology': 'الأمراض الجلدية',
    'general_medicine': 'الطب العام',
    'neurology': 'طب المخ والأعصاب',
    'gynecology': 'أمراض النساء والتوليد',
    'top_doctors': 'أفضل الأطباء',
    'see_all': 'عرض الكل',
    'next_appointment': 'الموعد القادم',
    'departments': 'الأقسام الطبية',
  };

  final enSpecialties = {
    'cardiology': 'Cardiology',
    'dentistry': 'Dentistry',
    'pediatrics': 'Pediatrics',
    'orthopedics': 'Orthopedics',
    'ophthalmology': 'Ophthalmology',
    'dermatology': 'Dermatology',
    'general_medicine': 'General Medicine',
    'neurology': 'Neurology',
    'gynecology': 'Gynecology',
    'top_doctors': 'Top Doctors',
    'see_all': 'See All',
    'next_appointment': 'Next Appointment',
    'departments': 'Departments',
  };

  arSpecialties.forEach((k, v) {
    if (!arJson.containsKey(k)) arJson[k] = v;
  });

  enSpecialties.forEach((k, v) {
    if (!enJson.containsKey(k)) enJson[k] = v;
  });

  final encoder = JsonEncoder.withIndent('  ');
  await arFile.writeAsString(encoder.convert(arJson));
  await enFile.writeAsString(encoder.convert(enJson));

  print('Translations updated successfully.');
}
