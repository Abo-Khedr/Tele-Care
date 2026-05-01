import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path/path.dart' as path;

class StorageRepository {
  final _storage = FirebaseStorage.instance;

  // Upload any file to a specific path and return its URL
  Future<String> uploadFile({
    required File file,
    required String bucketName, // e.g., 'profile_images' or 'medical_records'
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(file.path)}';
      final ref = _storage.ref().child(bucketName).child(fileName);
      
      final uploadTask = await ref.putFile(file);
      final publicUrl = await uploadTask.ref.getDownloadURL();
      
      return publicUrl;
    } catch (e) {
      debugPrint('DEBUG: Firebase storage upload error: $e');
      throw Exception('فشل في رفع الملف');
    }
  }

  Future<String> uploadChatFile(String chatId, File file) async {
    return uploadFile(
      file: file,
      bucketName: 'chats/$chatId',
    );
  }
}
