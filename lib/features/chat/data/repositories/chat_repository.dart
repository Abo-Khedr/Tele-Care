import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/chat_model.dart';

class ChatRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get chats for a specific user
  Stream<List<ChatRoom>> getUserChats(String userId) {
    // debugPrint('Getting chats for user: $userId');
    return _firestore
        .collection('chats')
        .where('participants', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      // debugPrint('Found ${snapshot.docs.length} chats for user $userId');
      final chats = snapshot.docs.map((doc) => ChatRoom.fromFirestore(doc)).toList();
      // Client-side sort
      chats.sort((a, b) => b.lastMessageTime.compareTo(a.lastMessageTime));
      return chats;
    });
  }

  // Get messages for a specific chat
  Stream<List<ChatMessage>> getChatMessages(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => ChatMessage.fromFirestore(doc)).toList();
    });
  }

  // Get a single chat room stream
  Stream<ChatRoom?> getChatRoom(String chatId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .snapshots()
        .map((doc) => doc.exists ? ChatRoom.fromFirestore(doc) : null);
  }

  // Send a message
  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
    required String receiverId,
    String? fileUrl,
    String? fileName,
    String type = 'text',
  }) async {
    final messageData = {
      'senderId': senderId,
      'text': text,
      'fileUrl': fileUrl,
      'fileName': fileName,
      'timestamp': FieldValue.serverTimestamp(),
      'isRead': false,
      'type': type,
    };

    // Add message to subcollection
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .add(messageData);

    // Update chat metadata
    String lastMsg = text;
    if (lastMsg.isEmpty) {
      if (type == 'image') {
        lastMsg = '📷 صورة';
      } else if (type == 'file') {
        lastMsg = '📁 ملف: ${fileName ?? ""}';
      }
    }

    await _firestore.collection('chats').doc(chatId).update({
      'lastMessage': lastMsg,
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCounts.$receiverId': FieldValue.increment(1),
    });
  }

  Future<String> createOrGetChat({
    required String currentUserId,
    required String otherUserId,
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    String? patientImage,
    String? doctorImage,
  }) async {
    // Check if chat exists by querying for chats containing the CURRENT user
    final query = await _firestore
        .collection('chats')
        .where('participants', arrayContains: currentUserId)
        .get();

    // Filter locally for the exact pair
    final matchingDocs = query.docs.where((doc) {
      final participants = List<String>.from(doc['participants']);
      return participants.contains(otherUserId);
    }).toList();

    if (matchingDocs.isNotEmpty) {
      return matchingDocs.first.id;
    }

    // Create new chat
    final docRef = await _firestore.collection('chats').add({
      'participants': [patientId, doctorId],
      'patientId': patientId,
      'doctorId': doctorId,
      'patientName': patientName,
      'doctorName': doctorName,
      'patientImage': patientImage,
      'doctorImage': doctorImage,
      'lastMessage': '',
      'lastMessageTime': FieldValue.serverTimestamp(),
      'unreadCounts': {
        patientId: 0,
        doctorId: 0,
      },
    });

    return docRef.id;
  }

  // Update chat status (close, block)
  Future<void> updateChatStatus(String chatId, String status, {String? blockedBy}) async {
    final data = {
      'status': status,
    };
    if (blockedBy != null) {
      data['blockedBy'] = blockedBy;
    }
    await _firestore.collection('chats').doc(chatId).update(data);
  }

  // Archive chat (Hide for specific user)
  Future<void> archiveChat(String chatId, String userId) async {
    await _firestore.collection('chats').doc(chatId).update({
      'archivedBy': FieldValue.arrayUnion([userId]),
    });
  }

  // Unarchive chat (Show for specific user)
  Future<void> unarchiveChat(String chatId, String userId) async {
    await _firestore.collection('chats').doc(chatId).update({
      'archivedBy': FieldValue.arrayRemove([userId]),
    });
  }

  // Mark messages as read
  Future<void> markChatAsRead(String chatId, String userId) async {
    await _firestore.collection('chats').doc(chatId).update({
      'unreadCounts.$userId': 0,
    });
  }

  // Delete a message
  Future<void> deleteMessage(String chatId, String messageId) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  // Typing indicator stream
  Stream<bool> isOtherTyping(String chatId, String currentUserId) {
    return _firestore
        .collection('chats')
        .doc(chatId)
        .snapshots()
        .map((doc) {
      if (!doc.exists) return false;
      final typing = Map<String, bool>.from(doc.data()?['typing'] ?? {});
      // Return true if anyone else EXCEPT me is typing
      return typing.entries.any((e) => e.key != currentUserId && e.value == true);
    });
  }

  // Pin a message
  Future<void> pinMessage(String chatId, String messageId, String text) async {
    await _firestore.collection('chats').doc(chatId).update({
      'pinnedMessageId': messageId,
      'pinnedMessageText': text,
    });
  }

  // Toggle star message
  Future<void> toggleStarMessage(String chatId, String messageId, bool isStarred) async {
    await _firestore
        .collection('chats')
        .doc(chatId)
        .collection('messages')
        .doc(messageId)
        .update({'isStarred': isStarred});
  }
}
