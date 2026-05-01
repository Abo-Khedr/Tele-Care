import 'package:cloud_firestore/cloud_firestore.dart';

class MedicalRecord {
  final String id;
  final String patientId;
  final String doctorId;
  final String specialization;
  final DateTime createdAt;
  final Map<String, dynamic> metadata; // Records specific data like LMP, EDD, Blood Type
  final List<MedicalVisit> visits;

  MedicalRecord({
    required this.id,
    required this.patientId,
    required this.doctorId,
    required this.specialization,
    required this.createdAt,
    this.metadata = const {},
    this.visits = const [],
  });

  factory MedicalRecord.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return MedicalRecord(
      id: doc.id,
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      specialization: data['specialization'] ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      metadata: data['metadata'] ?? {},
      visits: (data['visits'] as List? ?? [])
          .map((v) => MedicalVisit.fromMap(v))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'patientId': patientId,
      'doctorId': doctorId,
      'specialization': specialization,
      'createdAt': createdAt,
      'metadata': metadata,
      'visits': visits.map((v) => v.toMap()).toList(),
    };
  }
}

class MedicalVisit {
  final DateTime date;
  final String notes;
  final Map<String, dynamic> vitals; // weight, bp, glucose, etc.
  final List<String> attachments;
  final List<String> products;

  MedicalVisit({
    required this.date,
    required this.notes,
    this.vitals = const {},
    this.attachments = const [],
    this.products = const [],
  });

  factory MedicalVisit.fromMap(Map<String, dynamic> map) {
    return MedicalVisit(
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      notes: map['notes'] ?? '',
      vitals: map['vitals'] ?? {},
      attachments: List<String>.from(map['attachments'] ?? []),
      products: List<String>.from(map['products'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date,
      'notes': notes,
      'vitals': vitals,
      'attachments': attachments,
      'products': products,
    };
  }
}
