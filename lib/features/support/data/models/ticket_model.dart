import 'package:cloud_firestore/cloud_firestore.dart';

class TicketModel {
  final String id;
  final String userId;
  final String userName;
  final String userType; // 'patient' or 'doctor'
  final String subject;
  final String message;
  final String status; // 'open', 'in_progress', 'resolved', 'closed'
  final String priority; // 'low', 'medium', 'high'
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? adminReply;

  TicketModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userType,
    required this.subject,
    required this.message,
    required this.status,
    required this.priority,
    required this.createdAt,
    required this.updatedAt,
    this.adminReply,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'userType': userType,
      'subject': subject,
      'message': message,
      'status': status,
      'priority': priority,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'adminReply': adminReply,
    };
  }

  factory TicketModel.fromMap(Map<String, dynamic> map, String id) {
    return TicketModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? 'Unknown',
      userType: map['userType'] ?? 'patient',
      subject: map['subject'] ?? '',
      message: map['message'] ?? '',
      status: map['status'] ?? 'open',
      priority: map['priority'] ?? 'medium',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      adminReply: map['adminReply'],
    );
  }

  factory TicketModel.fromFirestore(DocumentSnapshot doc) {
    return TicketModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
  }

  TicketModel copyWith({
    String? status,
    String? adminReply,
    DateTime? updatedAt,
  }) {
    return TicketModel(
      id: id,
      userId: userId,
      userName: userName,
      userType: userType,
      subject: subject,
      message: message,
      status: status ?? this.status,
      priority: priority,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      adminReply: adminReply ?? this.adminReply,
    );
  }
}
