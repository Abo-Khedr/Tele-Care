import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String id;
  final String senderId;
  final String text;
  final String? fileUrl;
  final String? fileName;
  final DateTime timestamp;
  final bool isRead;
  final String type; // 'text', 'image', 'file'
  final bool isStarred;

  ChatMessage({
    required this.id,
    required this.senderId,
    required this.text,
    this.fileUrl,
    this.fileName,
    required this.timestamp,
    this.isRead = false,
    this.type = 'text',
    this.isStarred = false,
  });

  factory ChatMessage.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ChatMessage(
      id: doc.id,
      senderId: data['senderId'] ?? '',
      text: data['text'] ?? '',
      fileUrl: data['fileUrl'],
      fileName: data['fileName'],
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isRead: data['isRead'] ?? false,
      type: data['type'] ?? 'text',
      isStarred: data['isStarred'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'text': text,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': isRead,
      'type': type,
      'isStarred': isStarred,
    };
  }
}

class ChatRoom {
  final String id;
  final List<String> participants;
  final String lastMessage;
  final DateTime lastMessageTime;
  final Map<String, int> unreadCounts;
  final String patientId;
  final String doctorId;
  final String patientName;
  final String doctorName;
  final String? patientImage;
  final String? doctorImage;
  final String status; // 'active', 'closed', 'blocked'
  final String? blockedBy;
  final List<String> archivedBy;
  final String? pinnedMessageId;
  final String? pinnedMessageText;

  ChatRoom({
    required this.id,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageTime,
    required this.unreadCounts,
    required this.patientId,
    required this.doctorId,
    required this.patientName,
    required this.doctorName,
    this.patientImage,
    this.doctorImage,
    this.status = 'active',
    this.blockedBy,
    this.archivedBy = const [],
    this.pinnedMessageId,
    this.pinnedMessageText,
  });

  factory ChatRoom.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return ChatRoom(
      id: doc.id,
      participants: List<String>.from(data['participants'] ?? []),
      lastMessage: data['lastMessage'] ?? '',
      lastMessageTime: (data['lastMessageTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
      unreadCounts: Map<String, int>.from(data['unreadCounts'] ?? {}),
      patientId: data['patientId'] ?? '',
      doctorId: data['doctorId'] ?? '',
      patientName: data['patientName'] ?? 'Unknown',
      doctorName: data['doctorName'] ?? 'Unknown',
      patientImage: data['patientImage'],
      doctorImage: data['doctorImage'],
      status: data['status'] ?? 'active',
      blockedBy: data['blockedBy'],
      archivedBy: List<String>.from(data['archivedBy'] ?? []),
      pinnedMessageId: data['pinnedMessageId'],
      pinnedMessageText: data['pinnedMessageText'],
    );
  }
}
