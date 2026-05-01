import 'package:cloud_firestore/cloud_firestore.dart';

class PatientModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String gender;
  final DateTime birthDate;
  final String avatarUrl;

  PatientModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.gender,
    required this.birthDate,
    required this.avatarUrl,
  });

  // Factory constructor to create PatientModel from Firestore document
  factory PatientModel.fromFirestore(Map<String, dynamic> doc, String documentId) {
    return PatientModel(
      id: documentId,
      fullName: doc['fullName'] ?? '',
      email: doc['email'] ?? '',
      phone: doc['phone'] ?? '',
      gender: doc['gender'] ?? '',
      birthDate: (doc['birthDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      avatarUrl: doc['avatarUrl'] ?? '',
    );
  }

  // Method to convert PatientModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'gender': gender,
      'birthDate': birthDate,
      'avatarUrl': avatarUrl,
    };
  }

  // Copy with method for updating specific fields
  PatientModel copyWith({
    String? id,
    String? fullName,
    String? email,
    String? phone,
    String? gender,
    DateTime? birthDate,
    String? avatarUrl,
  }) {
    return PatientModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }

  // Calculate age from birthDate
  int get age {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }

  @override
  String toString() {
    return 'PatientModel{id: $id, fullName: $fullName, email: $email, phone: $phone, gender: $gender, birthDate: $birthDate, avatarUrl: $avatarUrl}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PatientModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
