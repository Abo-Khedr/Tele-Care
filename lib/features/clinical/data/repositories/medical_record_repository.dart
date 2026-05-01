import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/medical_record_model.dart';

class MedicalRecordRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of a specific medical record between a doctor and patient
  Stream<MedicalRecord?> getMedicalRecord(String patientId, String doctorId) {
    return _firestore
        .collection('medical_records')
        .where('patientId', isEqualTo: patientId)
        .where('doctorId', isEqualTo: doctorId)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        return MedicalRecord.fromFirestore(snapshot.docs.first);
      }
      return null;
    });
  }

  // Create a new medical record
  Future<String> createMedicalRecord(MedicalRecord record) async {
    try {
      final docRef = await _firestore.collection('medical_records').add(record.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint('Error creating medical record: $e');
      rethrow;
    }
  }

  // Add a visit to an existing record
  Future<void> addVisit(String recordId, MedicalVisit visit) async {
    try {
      await _firestore.collection('medical_records').doc(recordId).update({
        'visits': FieldValue.arrayUnion([visit.toMap()]),
      });
    } catch (e) {
      debugPrint('Error adding medical visit: $e');
      rethrow;
    }
  }

  // Update record metadata (LMP, EDD, etc.)
  Future<void> updateMetadata(String recordId, Map<String, dynamic> metadata) async {
    try {
      await _firestore.collection('medical_records').doc(recordId).update({
        'metadata': metadata,
      });
    } catch (e) {
      debugPrint('Error updating medical record metadata: $e');
      rethrow;
    }
  }
}
