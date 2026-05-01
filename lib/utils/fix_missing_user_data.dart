import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// أداة لإصلاح بيانات المستخدمين المفقودة في Firestore
class FixMissingUserData {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// التحقق من وجود مستند المستخدم في Firestore وإنشاؤه إذا كان مفقوداً
  static Future<bool> checkAndFixUserData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        debugPrint('No user is currently signed in');
        return false;
      }

      debugPrint('Checking user data for UID: ${user.uid}');
      
      // التحقق من وجود المستند
      final doc = await _firestore.collection('users').doc(user.uid).get();
      
      if (doc.exists) {
        debugPrint('User document exists');
        return true;
      }

      debugPrint('User document is missing. Creating it now...');
      
      // إنشاء المستند المفقود
      await _firestore.collection('users').doc(user.uid).set({
        'name': user.displayName ?? user.email?.split('@')[0] ?? 'مستخدم',
        'email': user.email ?? '',
        'role': 'patient', // افتراضياً مريض
        'doctorRef': 'doctors/mainDoctor',
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('User document created successfully');
      return true;
    } catch (e) {
      debugPrint('Error fixing user data: $e');
      return false;
    }
  }

  /// إصلاح بيانات مستخدم معين بواسطة UID
  static Future<bool> fixUserDataByUid(String uid, String email, String name) async {
    try {
      debugPrint('Creating user document for UID: $uid');
      
      await _firestore.collection('users').doc(uid).set({
        'name': name,
        'email': email,
        'role': 'patient',
        'doctorRef': 'doctors/mainDoctor',
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('User document created successfully');
      return true;
    } catch (e) {
      debugPrint('Error creating user document: $e');
      return false;
    }
  }
}
