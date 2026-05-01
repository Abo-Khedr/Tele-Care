import 'package:cloud_firestore/cloud_firestore.dart';

class Doctor {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String specialization;
  final String experience;
  final String description;
  final bool verified;
  final String imageUrl;
  final double rating;
  final int reviewCount;
  final String location;
  final String workingHours;
  final double? price;
  final List<int> workingDays; // 1 = Monday, 7 = Sunday
  final String scheduleStartTime; // "09:00"
  final String scheduleEndTime; // "17:00"
  final String status; // 'active', 'pending'
  final int appointmentDuration; // Duration in minutes (e.g., 15, 30, 60)
  final List<String> acceptedInsurance; // Insurance providers accepted
  final DateTime createdAt;
  final bool allowOnlinePayment;

  Doctor({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.specialization,
    required this.experience,
    required this.description,
    required this.verified,
    required this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.location,
    required this.workingHours,
    this.price,
    this.workingDays = const [], // Default: None (Doctor must set availability)
    this.scheduleStartTime = "09:00",
    this.scheduleEndTime = "17:00",
    this.status = 'active',
    this.appointmentDuration = 30,
    this.acceptedInsurance = const [],
    required this.createdAt,
    this.allowOnlinePayment = false,
  });

  // Factory constructor to create Doctor from Firestore document
  factory Doctor.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Doctor.fromMap(data, id: doc.id);
  }

  // New fromMap to support Supabase
  factory Doctor.fromMap(Map<String, dynamic> data, {String? id}) {
    return Doctor(
      id: id ?? data['id'] ?? data['uid'] ?? '',
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      specialization: data['specialization'] ?? '',
      experience: data['experience'] ?? '',
      description: data['description'] ?? '',
      verified: data['verified'] ?? false,
      imageUrl: data['imageUrl'] ?? '',
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewCount: data['reviewCount'] ?? 0,
      location: data['location'] ?? 'المركز الطبي للرعاية الصحية',
      workingHours: data['workingHours'] ?? 'الإثنين - الجمعة: 9:00 ص - 5:00 م',
      price: (data['price'] ?? 0.0).toDouble(),
      workingDays: List<int>.from(data['workingDays'] ?? []),
      scheduleStartTime: data['scheduleStartTime'] ?? "09:00",
      scheduleEndTime: data['scheduleEndTime'] ?? "17:00",
      status: data['status'] ?? 'active',
      appointmentDuration: data['appointmentDuration'] ?? 30,
      acceptedInsurance: List<String>.from(data['acceptedInsurance'] ?? []),
      createdAt: data['createdAt'] is Timestamp 
          ? (data['createdAt'] as Timestamp).toDate() 
          : (data['createdAt'] != null ? DateTime.parse(data['createdAt'].toString()) : DateTime.now()),
      allowOnlinePayment: data['allowOnlinePayment'] ?? false,
    );
  }

  // Convert Doctor to Map for Store
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'specialization': specialization,
      'experience': experience,
      'description': description,
      'verified': verified,
      'imageUrl': imageUrl,
      'rating': rating,
      'reviewCount': reviewCount,
      'location': location,
      'workingHours': workingHours,
      'price': price ?? 0.0,
      'workingDays': workingDays,
      'scheduleStartTime': scheduleStartTime,
      'scheduleEndTime': scheduleEndTime,
      'status': status,
      'appointmentDuration': appointmentDuration,
      'acceptedInsurance': acceptedInsurance,
      'createdAt': createdAt.toIso8601String(),
      'allowOnlinePayment': allowOnlinePayment,
    };
  }

  // Create a copy with updated fields
  Doctor copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? specialization,
    String? experience,
    String? description,
    bool? verified,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    String? location,
    String? workingHours,
    double? price,
    List<int>? workingDays,
    String? scheduleStartTime,
    String? scheduleEndTime,
    String? status,
    int? appointmentDuration,
    List<String>? acceptedInsurance,
    DateTime? createdAt,
    bool? allowOnlinePayment,
  }) {
    return Doctor(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      specialization: specialization ?? this.specialization,
      experience: experience ?? this.experience,
      description: description ?? this.description,
      verified: verified ?? this.verified,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      location: location ?? this.location,
      workingHours: workingHours ?? this.workingHours,
      price: price ?? this.price,
      workingDays: workingDays ?? this.workingDays,
      scheduleStartTime: scheduleStartTime ?? this.scheduleStartTime,
      scheduleEndTime: scheduleEndTime ?? this.scheduleEndTime,
      status: status ?? this.status,
      appointmentDuration: appointmentDuration ?? this.appointmentDuration,
      acceptedInsurance: acceptedInsurance ?? this.acceptedInsurance,
      createdAt: createdAt ?? this.createdAt,
      allowOnlinePayment: allowOnlinePayment ?? this.allowOnlinePayment,
    );
  }
}
