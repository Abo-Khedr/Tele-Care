import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String patientUid;
  final String doctorUid;
  final DateTime dateTime;
  final String status;
  final String notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? doctorName;
  final String? doctorSpecialization;
  final String type;
  final String patientName;
  final String? videoCallUrl;
  final bool isCallActive;

  Appointment({
    required this.id,
    required this.patientUid,
    required this.doctorUid,
    required this.dateTime,
    required this.status,
    required this.notes,
    required this.createdAt,
    this.updatedAt,
    this.doctorName,
    this.doctorSpecialization,
    this.type = 'video_call',
    this.patientName = '',
    this.videoCallUrl,
    this.isCallActive = false,
  });

  // Getter to check if appointment is pending
  bool get isPending => status.toLowerCase() == 'pending';

  // Getter to check if appointment is confirmed
  bool get isConfirmed => status.toLowerCase() == 'confirmed';

  // Getter to check if appointment is rejected
  bool get isRejected => status.toLowerCase() == 'rejected';

  // Factory constructor to create Appointment from Firestore QueryDocumentSnapshot
  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Appointment(
      id: doc.id,
      patientUid: data['patientUid'] ?? '',
      doctorUid: data['doctorUid'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      notes: data['notes'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
      doctorName: data['doctorName'],
      doctorSpecialization: data['doctorSpecialization'],
      type: data['type'] ?? 'video_call',
      patientName: data['patientName'] ?? '',
      videoCallUrl: data['videoCallUrl'],
      isCallActive: data['isCallActive'] ?? false,
    );
  }

  // Factory constructor for creating from Map (used in repository)
  factory Appointment.fromMap(Map<String, dynamic> data, String documentId) {
    return Appointment(
      id: documentId,
      patientUid: data['patientUid'] ?? '',
      doctorUid: data['doctorUid'] ?? '',
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      notes: data['notes'] ?? '',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null ? (data['updatedAt'] as Timestamp).toDate() : null,
      doctorName: data['doctorName'],
      doctorSpecialization: data['doctorSpecialization'],
      type: data['type'] ?? 'video_call',
      patientName: data['patientName'] ?? '',
      videoCallUrl: data['videoCallUrl'],
      isCallActive: data['isCallActive'] ?? false,
    );
  }

  // Method to convert Appointment to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'patientUid': patientUid,
      'doctorUid': doctorUid,
      'dateTime': Timestamp.fromDate(dateTime),
      'status': status,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'doctorName': doctorName,
      'doctorSpecialization': doctorSpecialization,
      'type': type,
      'patientName': patientName,
      'videoCallUrl': videoCallUrl,
      'isCallActive': isCallActive,
    };
  }

  // Copy with method for updating specific fields
  Appointment copyWith({
    String? id,
    String? patientUid,
    String? doctorUid,
    DateTime? dateTime,
    String? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? doctorName,
    String? doctorSpecialization,
    String? type,
    String? patientName,
    String? videoCallUrl,
    bool? isCallActive,
  }) {
    return Appointment(
      id: id ?? this.id,
      patientUid: patientUid ?? this.patientUid,
      doctorUid: doctorUid ?? this.doctorUid,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialization: doctorSpecialization ?? this.doctorSpecialization,
      type: type ?? this.type,
      patientName: patientName ?? this.patientName,
      videoCallUrl: videoCallUrl ?? this.videoCallUrl,
      isCallActive: isCallActive ?? this.isCallActive,
    );
  }

  @override
  String toString() {
    return 'Appointment{id: $id, patientUid: $patientUid, doctorUid: $doctorUid, dateTime: $dateTime, status: $status}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Appointment && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
