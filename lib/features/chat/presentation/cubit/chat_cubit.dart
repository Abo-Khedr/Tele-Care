import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/chat/data/models/chat_model.dart';
import 'package:tele_care/features/chat/data/repositories/chat_repository.dart';
import 'package:tele_care/repositories/storage_repository.dart';
import 'chat_state.dart';

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository _chatRepository;
  final StorageRepository _storageRepository;

  ChatCubit(
    this._chatRepository,
    this._storageRepository,
  ) : super(const ChatState());

  Stream<List<ChatRoom>> getUserChats(String userId) {
    return _chatRepository.getUserChats(userId);
  }

  Stream<List<ChatMessage>> getChatMessages(String chatId) {
    return _chatRepository.getChatMessages(chatId);
  }

  Stream<ChatRoom?> getChatRoom(String chatId) {
    return _chatRepository.getChatRoom(chatId);
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String text,
    required String receiverId,
    String senderName = 'مستخدم',
  }) async {
    try {
      await _chatRepository.sendMessage(
        chatId: chatId,
        senderId: senderId,
        text: text,
        receiverId: receiverId,
      );
    } catch (e) {
      debugPrint('Error sending message: $e');
      emit(state.copyWith(errorMessage: 'فشل في إرسال الرسالة'));
      rethrow;
    }
  }

  Future<String> startChat({
    required String currentUserId,
    required String otherUserId,
    required String patientId,
    required String doctorId,
    required String patientName,
    required String doctorName,
    String? patientImage,
    String? doctorImage,
  }) async {
    try {
      return await _chatRepository.createOrGetChat(
        currentUserId: currentUserId,
        otherUserId: otherUserId,
        patientId: patientId,
        doctorId: doctorId,
        patientName: patientName,
        doctorName: doctorName,
        patientImage: patientImage,
        doctorImage: doctorImage,
      );
    } catch (e) {
      debugPrint('Error starting chat: $e');
      emit(state.copyWith(errorMessage: 'فشل في بدء المحادثة'));
      rethrow;
    }
  }

  Future<void> markAsRead(String chatId, String userId) async {
    try {
      await _chatRepository.markChatAsRead(chatId, userId);
    } catch (e) {
      debugPrint('Error marking as read: $e');
    }
  }

  Future<void> updateStatus(String chatId, String status, {String? blockedBy}) async {
    try {
      await _chatRepository.updateChatStatus(chatId, status, blockedBy: blockedBy);
    } catch (e) {
      debugPrint('Error updating chat status: $e');
      emit(state.copyWith(errorMessage: 'فشل في تحديث حالة المحادثة'));
    }
  }

  Future<void> archiveChat(String chatId, String userId) async {
    try {
      await _chatRepository.archiveChat(chatId, userId);
    } catch (e) {
      debugPrint('Error archiving chat: $e');
      emit(state.copyWith(errorMessage: 'فشل في أرشفة المحادثة'));
    }
  }

  Future<void> unarchiveChat(String chatId, String userId) async {
    try {
      await _chatRepository.unarchiveChat(chatId, userId);
    } catch (e) {
      debugPrint('Error unarchiving chat: $e');
      emit(state.copyWith(errorMessage: 'فشل في إلغاء أرشفة المحادثة'));
    }
  }

  Future<void> deleteMessage(String chatId, String messageId) async {
    try {
      await _chatRepository.deleteMessage(chatId, messageId);
    } catch (e) {
      debugPrint('Error deleting message: $e');
      emit(state.copyWith(errorMessage: 'فشل في حذف الرسالة'));
    }
  }

  Future<void> sendFileMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required File file,
    required String type, // 'image' or 'file'
    String text = '',
    String senderName = 'مستخدم',
  }) async {
    try {
      emit(state.copyWith(isLoading: true));
      
      // 1. Upload file
      final fileUrl = await _storageRepository.uploadChatFile(chatId, file);
      final fileName = file.path.split('/').last;

      // 2. Send message with URL
      await _chatRepository.sendMessage(
        chatId: chatId,
        senderId: senderId,
        text: text,
        receiverId: receiverId,
        fileUrl: fileUrl,
        fileName: fileName,
        type: type,
      );

      emit(state.copyWith(isLoading: false));
    } catch (e) {
      debugPrint('Error sending file message: $e');
      emit(state.copyWith(isLoading: false, errorMessage: 'فشل في إرسال الملف'));
    }
  }

  // Clear error message
  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  // Search messages in a chat
  Future<void> searchMessages(String chatId, String query) async {
    if (query.isEmpty) {
      emit(state.copyWith(searchResults: []));
      return;
    }
    
    try {
      emit(state.copyWith(isLoading: true));
      // Fetch recent messages and filter client-side
      final messages = await _chatRepository.getChatMessages(chatId).first;
      final results = messages.where((m) => 
        m.text.toLowerCase().contains(query.toLowerCase())
      ).toList();
      
      emit(state.copyWith(isLoading: false, searchResults: results));
    } catch (e) {
      debugPrint('Error searching messages: $e');
      emit(state.copyWith(isLoading: false, searchResults: []));
    }
  }

  // Clear search results
  void clearSearch() {
    emit(state.copyWith(searchResults: []));
  }

  // Unpin a message
  Future<void> unpinMessage(String chatId) async {
    try {
      // Clear pinned fields
      await _chatRepository.pinMessage(chatId, '', '');
    } catch (e) {
      debugPrint('Error unpinning message: $e');
    }
  }

  // Typing indicator
  Stream<bool> isOtherTyping(String chatId, String currentUserId) {
    return _chatRepository.isOtherTyping(chatId, currentUserId);
  }

  // Pin message
  Future<void> pinMessage(String chatId, String messageId, String text) async {
    try {
      await _chatRepository.pinMessage(chatId, messageId, text);
    } catch (e) {
      debugPrint('Error pinning message: $e');
    }
  }

  // Toggle star
  Future<void> toggleStarMessage(String chatId, String messageId, bool isStarred) async {
    try {
      await _chatRepository.toggleStarMessage(chatId, messageId, isStarred);
    } catch (e) {
      debugPrint('Error starring message: $e');
    }
  }
}
