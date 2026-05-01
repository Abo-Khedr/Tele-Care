import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // 'patient' | 'doctor'
  final String? doctorCode; // only for doctors
  final String? specialization; // only for doctors
  final DateTime createdAt;
  final String? imageUrl;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? bloodType;
  final int? appointmentsCount;
  final int? recordsCount;
  final bool isApproved;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.doctorCode,
    this.specialization,
    required this.createdAt,
    this.imageUrl,
    this.gender,
    this.dateOfBirth,
    this.bloodType,
    this.appointmentsCount = 0,
    this.recordsCount = 0,
    this.isApproved = true, // Default to true for patients
  });

  // Getter for compatibility with code expecting 'phoneNumber'
  String get phoneNumber => phone;

  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return AppUser(
      uid: data['uid'] ?? doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? data['phoneNumber'] ?? '',
      role: data['role'] ?? 'patient',
      doctorCode: data['doctorCode'],
      specialization: data['specialization'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      imageUrl: data['imageUrl'],
      gender: data['gender'],
      dateOfBirth: (data['dateOfBirth'] as Timestamp?)?.toDate(),
      bloodType: data['bloodType'],
      appointmentsCount: data['appointmentsCount'] ?? 0,
      recordsCount: data['recordsCount'] ?? 0,
      isApproved: data['isApproved'] ?? true,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'uid': uid,
        'name': name,
        'email': email,
        'phone': phone,
        'role': role,
        'doctorCode': doctorCode,
        'specialization': specialization,
        'createdAt': Timestamp.fromDate(createdAt),
        'imageUrl': imageUrl,
        'gender': gender,
        'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
        'bloodType': bloodType,
        'appointmentsCount': appointmentsCount,
        'recordsCount': recordsCount,
        'isApproved': isApproved,
      };

  Map<String, dynamic> toMap() => toFirestore();

  AppUser copyWith({
    String? uid,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? doctorCode,
    String? specialization,
    DateTime? createdAt,
    String? imageUrl,
    String? gender,
    DateTime? dateOfBirth,
    String? bloodType,
    int? appointmentsCount,
    int? recordsCount,
    bool? isApproved,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      doctorCode: doctorCode ?? this.doctorCode,
      specialization: specialization ?? this.specialization,
      createdAt: createdAt ?? this.createdAt,
      imageUrl: imageUrl ?? this.imageUrl,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      bloodType: bloodType ?? this.bloodType,
      appointmentsCount: appointmentsCount ?? this.appointmentsCount,
      recordsCount: recordsCount ?? this.recordsCount,
      isApproved: isApproved ?? this.isApproved,
    );
  }

  bool get isDoctor => role == 'doctor';
  bool get isPatient => role == 'patient';
}
