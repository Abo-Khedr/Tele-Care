import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:tele_care/core/models/app_user.dart';

// REQUIRED FIRESTORE RULES:
// doctor_codes collection:
//   - read: only authenticated users (to validate)
//   - write: only admin (via admin SDK or console)
// users collection:
//   - read/write: only the user themselves (request.auth.uid == resource.data.uid)

class AuthRepository {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AppUser> signIn(String email, String password) async {
    final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final user = await getCurrentUser(userCredential.user!.uid);
    if (user == null) {
      throw Exception('User data not found in Firestore');
    }
    return user;
  }

  Future<AppUser> registerPatient({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = userCredential.user!.uid;

    final appUser = AppUser(
      uid: uid,
      name: name,
      email: email,
      phone: phone,
      role: 'patient',
      createdAt: DateTime.now(),
      isApproved: true,
    );

    await _firestore.collection('users').doc(uid).set(appUser.toFirestore());
    return appUser;
  }

  Future<AppUser> registerDoctor({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String doctorCode,
    required String specialization,
  }) async {
    final isValid = await validateDoctorCode(doctorCode);
    if (!isValid) {
      throw Exception('invalid_code');
    }

    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    final uid = userCredential.user!.uid;

    final appUser = AppUser(
      uid: uid,
      name: name,
      email: email,
      phone: phone,
      role: 'doctor',
      doctorCode: doctorCode,
      specialization: specialization,
      createdAt: DateTime.now(),
      isApproved: true, // Approved immediately with valid code
    );

    await _firestore.collection('users').doc(uid).set(appUser.toFirestore());
    
    // Create corresponding Doctor profile in the doctors collection
    final defaultDoctor = {
      'id': uid,
      'name': name,
      'email': email,
      'phone': phone,
      'specialization': specialization,
      'experience': '1 سنة خبرة', // Default
      'description': '',
      'imageUrl': '',
      'rating': 5.0,
      'reviewCount': 0,
      'price': 100.0,
      'location': 'غير محدد',
      'workingHours': '10:00 ص - 06:00 م',
      'verified': true,
      'status': 'active',
      'workingDays': [1, 2, 3, 4, 5],
      'scheduleStartTime': '10:00',
      'scheduleEndTime': '18:00',
      'appointmentDuration': 30,
      'createdAt': FieldValue.serverTimestamp(),
      'allowOnlinePayment': true,
      'isApproved': true,
    };
    await _firestore.collection('doctors').doc(uid).set(defaultDoctor);
    
    await markCodeAsUsed(doctorCode, uid);
    return appUser;
  }

  Future<bool> validateDoctorCode(String code) async {
    // 123TC is a permanent master code for all doctors
    if (code == '123TC' || code == 'MASTER2024') return true;
    try {
      final doc = await _firestore.collection('doctor_codes').where('code', isEqualTo: code).get();
      if (doc.docs.isEmpty) return false;
      final data = doc.docs.first.data();
      return data['isUsed'] == false;
    } catch (e) {
      return false;
    }
  }

  Future<void> markCodeAsUsed(String code, String uid) async {
    // Do not mark permanent master codes as used
    if (code == '123TC' || code == 'MASTER2024') return;
    
    final doc = await _firestore.collection('doctor_codes').where('code', isEqualTo: code).get();
    if (doc.docs.isNotEmpty) {
      await doc.docs.first.reference.update({
        'isUsed': true,
        'usedBy': uid,
      });
    }
  }

  Future<void> resetPassword(String email) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null || user.email == null) {
      throw Exception('no_user');
    }

    // Re-authenticate first
    final credential = EmailAuthProvider.credential(
      email: user.email!,
      password: currentPassword,
    );
    await user.reauthenticateWithCredential(credential);

    // Then update password
    await user.updatePassword(newPassword);
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  Future<AppUser?> getCurrentUser(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (doc.exists) {
      return AppUser.fromFirestore(doc);
    }
    return null;
  }

  Future<void> updateProfileData(String uid, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(uid).update(data);
  }

  Future<String> uploadProfileImage(String uid, String role, dynamic imageFile) async {
    final storage = FirebaseStorage.instance;
    final path = role == 'doctor' ? 'doctors' : 'patients';
    final ref = storage.ref().child('$path/$uid.jpg');
    
    // Check if it's a File or XFile or path
    if (imageFile is File) {
      await ref.putFile(imageFile);
    } else {
      throw Exception('Unsupported image file type');
    }
    
    return await ref.getDownloadURL();
  }
}
