import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:tele_care/features/doctor/data/models/doctor.dart';

class DoctorRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get main doctor data
  Future<Doctor?> getMainDoctor() async {
    try {
      final doc = await _firestore.collection('doctors').doc('mainDoctor').get();
      if (doc.exists) {
        return Doctor.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Stream of specific doctor data
  Stream<Doctor?> getDoctorStream(String uid) {
    return _firestore
        .collection('doctors')
        .doc(uid)
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return Doctor.fromFirestore(doc);
      }
      return null;
    });
  }

  // Stream of main doctor data (for real-time updates)
  Stream<Doctor?> getMainDoctorStream() {
    return _firestore
        .collection('doctors')
        .doc('mainDoctor')
        .snapshots()
        .map((doc) {
      if (doc.exists) {
        return Doctor.fromFirestore(doc);
      }
      return null;
    });
  }

  // Update doctor information
  Future<void> updateDoctor(String doctorId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('doctors').doc(doctorId).update(data);
    } catch (e) {
      rethrow;
    }
  }

  // Get doctor by ID with Auto-Repair for old accounts
  Future<Doctor?> getDoctorById(String doctorId) async {
    try {
      final doc = await _firestore.collection('doctors').doc(doctorId).get();
      if (doc.exists) {
        return Doctor.fromFirestore(doc);
      }
      
      // Auto-repair: if doctor missing, check users collection
      final userDoc = await _firestore.collection('users').doc(doctorId).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        if (userData['role'] == 'doctor') {
          // Create the doctor profile on the fly
          final defaultDoctor = {
            'id': doctorId,
            'name': userData['name'] ?? '',
            'email': userData['email'] ?? '',
            'phone': userData['phone'] ?? '',
            'specialization': userData['specialization'] ?? 'general_medicine',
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
          await _firestore.collection('doctors').doc(doctorId).set(defaultDoctor);
          // Return the new doctor
          final newDoc = await _firestore.collection('doctors').doc(doctorId).get();
          return Doctor.fromFirestore(newDoc);
        }
      }
      
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Get all approved doctors (for patient view)
  Future<List<Doctor>> getAllDoctors() async {
    try {
      final snapshot = await _firestore
          .collection('doctors')
          //.where('isApproved', isEqualTo: true)
          .get();
      
      final doctors = snapshot.docs.map((doc) {
        return Doctor.fromFirestore(doc);
      })
      .toList();

      doctors.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return doctors;
    } catch (e) {
      debugPrint('Error getting all doctors: $e');
      rethrow;
    }
  }

  // Stream of all approved doctors (real-time updates)
  Stream<List<Doctor>> getAllDoctorsStream() {
    return _firestore
        .collection('doctors')
        .snapshots()
        .map((snapshot) {
          final doctors = snapshot.docs.map((doc) {
            // Temporarily lenient to show any doctor in the database
            return Doctor.fromFirestore(doc);
          })
          .toList();
          
          doctors.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return doctors;
        });
  }

  // Stream of specialties
  Stream<List<String>> getSpecialtiesStream() {
    return _firestore
        .collection('specialties')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toList();
    });
  }

  // Stream of insurance providers
  Stream<List<String>> getInsuranceProvidersStream() {
    return _firestore
        .collection('insurance_providers')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => doc.id).toList();
    });
  }

  // Search doctors by name or specialty
  Future<List<Doctor>> searchDoctors(String query) async {
    try {
      final snapshot = await _firestore
          .collection('doctors')
          .where('isApproved', isEqualTo: true)
          .get();
      
      final doctors = snapshot.docs.map((doc) => Doctor.fromFirestore(doc)).toList();
      
      // Filter locally by name or specialty
      return doctors.where((doctor) {
        final nameLower = doctor.name.toLowerCase();
        final specialtyLower = doctor.specialization.toLowerCase();
        final queryLower = query.toLowerCase();
        
        return nameLower.contains(queryLower) || specialtyLower.contains(queryLower);
      }).toList();
    } catch (e) {
      debugPrint('Error searching doctors: $e');
      rethrow;
    }
  }


  // Create default doctor data if not exists
  Future<void> createDefaultDoctor() async {
    try {
      final docRef = _firestore.collection('doctors').doc('mainDoctor');
      final doc = await docRef.get();
      
      if (!doc.exists) {
        // Create a default doctor if none exists to ensure some data is visible
        final defaultDoctor = Doctor(
          id: 'mainDoctor',
          name: 'د. منار صلاح',
          email: 'manarsalah3200@gmail.com',
          phone: '01109057028',
          specialization: 'أمراض جلدية',
          experience: '5 سنوات خبرة',
          description: 'ماجستير – جامعة الزقازيق\nأخصائي الأمراض الجلدية والتجميل والليزر',
          imageUrl: 'https://img.freepik.com/free-photo/female-doctor-hospital-with-stethoscope_23-2148827715.jpg',
          rating: 4.9,
          reviewCount: 124,
          price: 200.0,
          location: 'الزقازيق - شارع المحافظة',
          workingHours: 'يومياً من 2 ظهراً لـ 10 مساءً',
          verified: true,
          status: 'active',
          workingDays: [1, 2, 3, 4, 5, 6],
          scheduleStartTime: '14:00',
          scheduleEndTime: '22:00',
          appointmentDuration: 30,
          createdAt: DateTime.now(),
        );

        await _firestore.collection('doctors').doc('mainDoctor').set(defaultDoctor.toMap());
        debugPrint('DEBUG: Default main doctor created successfully.');
      } else {
        // Update missing fields if document exists
        final data = doc.data() as Map<String, dynamic>;
        if (!data.containsKey('workingDays') || !data.containsKey('scheduleStartTime') || !data.containsKey('appointmentDuration')) {
          await docRef.update({
            'workingDays': [1, 2, 3, 4, 5, 6],
            'scheduleStartTime': "14:00",
            'scheduleEndTime': "22:00",
            'appointmentDuration': 30,
            'price': 200.0,
          });
        }
      }
    } catch (e) {
      debugPrint('Error creating default doctor: $e');
      rethrow;
    }
  }

  // Upload doctor image to Firebase Storage
  Future<String> uploadDoctorImage(String doctorId, File imageFile) async {
    try {
      final fileExt = imageFile.path.split('.').last;
      final fileName = '$doctorId.$fileExt';
      final ref = FirebaseStorage.instance.ref().child('avatars/$fileName');

      await ref.putFile(imageFile);
      final String downloadUrl = await ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      debugPrint('Error uploading doctor image: $e');
      rethrow;
    }
  }
}
