import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String id;
  final String title;
  final String message;
  final String type; // 'info', 'warning', 'success', 'promotion'
  final bool isActive;
  final DateTime createdAt;
  final DateTime? expiresAt;

  Announcement({
    required this.id,
    required this.title,
    required this.message,
    this.type = 'info',
    this.isActive = true,
    required this.createdAt,
    this.expiresAt,
  });

  // Factory constructor from Firestore
  factory Announcement.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Announcement.fromMap(data, id: doc.id);
  }

  // Factory constructor from Map
  factory Announcement.fromMap(Map<String, dynamic> data, {String? id}) {
    return Announcement(
      id: id ?? data['id'] ?? '',
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      type: data['type'] ?? 'info',
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] is Timestamp 
          ? (data['createdAt'] as Timestamp).toDate() 
          : (data['createdAt'] != null ? DateTime.parse(data['createdAt'].toString()) : DateTime.now()),
      expiresAt: data['expiresAt'] != null
          ? (data['expiresAt'] is Timestamp 
              ? (data['expiresAt'] as Timestamp).toDate() 
              : DateTime.parse(data['expiresAt'].toString()))
          : null,
    );
  }

  // Convert to Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'expiresAt': expiresAt != null ? Timestamp.fromDate(expiresAt!) : null,
    };
  }

  // Check if announcement is expired
  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }

  // Check if announcement should be displayed
  bool get shouldDisplay {
    return isActive && !isExpired;
  }

  // Copy with
  Announcement copyWith({
    String? id,
    String? title,
    String? message,
    String? type,
    bool? isActive,
    DateTime? createdAt,
    DateTime? expiresAt,
  }) {
    return Announcement(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
    );
  }
}
