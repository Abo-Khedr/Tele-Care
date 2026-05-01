import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/appointment.dart';

class AppointmentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create new appointment
  Future<String> createAppointment(Appointment appointment) async {
    try {
      final docRef = await _firestore.collection('appointments').add(appointment.toMap());
      return docRef.id;
    } catch (e) {
      rethrow;
    }
  }

  // Get appointments for a patient
  Stream<List<Appointment>> getPatientAppointments(String patientUid) {
    return _firestore
        .collection('appointments')
        .where('patientUid', isEqualTo: patientUid)
        // Temporarily removed orderBy to work without index
        // .orderBy('dateTime', descending: true)
        .snapshots()
        .map((snapshot) {
      final appointments = snapshot.docs.map((doc) => Appointment.fromFirestore(doc)).toList();
      // Sort locally instead
      appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return appointments;
    });
  }

  // Get appointments for a doctor
  Stream<List<Appointment>> getDoctorAppointments(String doctorUid) {
    return _firestore
        .collection('appointments')
        .where('doctorUid', isEqualTo: doctorUid)
        // Temporarily removed orderBy to work without index
        // .orderBy('dateTime', descending: true)
        .snapshots()
        .map((snapshot) {
      final appointments = snapshot.docs.map((doc) => Appointment.fromFirestore(doc)).toList();
      // Sort locally instead
      appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      return appointments;
    });
  }

  // Update appointment status
  Future<void> updateAppointmentStatus(
    String appointmentId, 
    String? status, {
    String? notes, 
    String? videoCallUrl,
    bool? isCallActive,
  }) async {
    try {
      Map<String, dynamic> updateData = {};
      if (status != null) updateData['status'] = status;
      if (notes != null) updateData['notes'] = notes;
      if (videoCallUrl != null) updateData['videoCallUrl'] = videoCallUrl;
      if (isCallActive != null) updateData['isCallActive'] = isCallActive;
      
      if (updateData.isNotEmpty) {
        await _firestore.collection('appointments').doc(appointmentId).update(updateData);
      }
    } catch (e) {
      rethrow;
    }
  }

  // Get appointment by ID
  Future<Appointment?> getAppointmentById(String appointmentId) async {
    try {
      final doc = await _firestore.collection('appointments').doc(appointmentId).get();
      if (doc.exists) {
        return Appointment.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  // Delete appointment
  Future<void> deleteAppointment(String appointmentId) async {
    try {
      await _firestore.collection('appointments').doc(appointmentId).delete();
    } catch (e) {
      rethrow;
    }
  }

  // Get appointments for a specific doctor on a specific date
  Future<List<Appointment>> getDoctorAppointmentsForDate(String doctorId, DateTime date) async {
    try {
      // Get start and end of the day
      final startOfDay = DateTime(date.year, date.month, date.day, 0, 0, 0);
      final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

      final snapshot = await _firestore
          .collection('appointments')
          .where('doctorUid', isEqualTo: doctorId)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('dateTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('dateTime', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Appointment.fromFirestore(doc))
          .where((a) => a.status == 'pending' || a.status == 'confirmed')
          .toList();
    } catch (e) {
      debugPrint('Error getting appointments for date: $e');
      return [];
    }
  }

  // Check if a specific time slot is available
  Future<bool> isTimeSlotAvailable(String doctorId, DateTime dateTime) async {
    try {
      // Check for appointments within 30 minutes of the requested time
      final startTime = dateTime.subtract(Duration(minutes: 29));
      final endTime = dateTime.add(Duration(minutes: 29));

      final snapshot = await _firestore
          .collection('appointments')
          .where('doctorUid', isEqualTo: doctorId)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startTime))
          .where('dateTime', isLessThanOrEqualTo: Timestamp.fromDate(endTime))
          .orderBy('dateTime', descending: true)
          .get();

      final conflictingAppointments = snapshot.docs
          .map((doc) => Appointment.fromFirestore(doc))
          .where((a) => a.status == 'pending' || a.status == 'confirmed')
          .toList();

      return conflictingAppointments.isEmpty;
    } catch (e) {
      debugPrint('Error checking time slot availability: $e');
      return false;
    }
  }

  // Fetch appointments with pagination
  Future<QuerySnapshot> fetchAppointmentsPaged({
    required String field, // 'patientUid' or 'doctorUid'
    required String uid,
    required int limit,
    DocumentSnapshot? lastDocument,
    bool? isUpcoming,
  }) async {
    try {
      Query query = _firestore
          .collection('appointments')
          .where(field, isEqualTo: uid);

      if (isUpcoming != null) {
        if (isUpcoming) {
          // Upcoming: Status is pending, confirmed, upcoming, or accepted
          query = query.where('status', whereIn: ['pending', 'confirmed', 'upcoming', 'accepted']);
        } else {
          // Past: Status is completed, cancelled, or rejected
          query = query.where('status', whereIn: ['completed', 'cancelled', 'rejected']);
        }
      }

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      return await query.limit(limit).get();
    } catch (e) {
      debugPrint('Error fetching appointments: $e');
      rethrow;
    }
  }

  // Get appointment counts (Efficient Aggregation)
  Future<Map<String, int>> getAppointmentCounts(String doctorUid) async {
    try {
      debugPrint('DEBUG: Executing getAppointmentCounts [NEW LOGIC V2] for $doctorUid');
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day, 0, 0, 0);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      // 1. Today's Total Appointments (Workload logic: All scheduled for today)
      final todayQuery = _firestore
          .collection('appointments')
          .where('doctorUid', isEqualTo: doctorUid)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('dateTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .where('status', whereIn: ['pending', 'confirmed', 'completed']) // Count active/done logic
          .count();

      // 2. Pending Requests (Future/Actionable only)
      // NOTE: Might require Firestore Composite Index (doctorUid + status + dateTime)
      final pendingQuery = _firestore
          .collection('appointments')
          .where('doctorUid', isEqualTo: doctorUid)
          .where('status', isEqualTo: 'pending')
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(now)) 
          .count();

      // 3. Completed Today (Daily Achievement) - Instead of All-Time Confirmed
      final completedTodayQuery = _firestore
          .collection('appointments')
          .where('doctorUid', isEqualTo: doctorUid)
          .where('dateTime', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('dateTime', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .where('status', isEqualTo: 'completed')
          .count();

      final snapshots = await Future.wait([
        todayQuery.get(),
        pendingQuery.get(),
        completedTodayQuery.get(),
      ]);

      debugPrint('DEBUG: Counts Result -> Today: ${snapshots[0].count}, Pending: ${snapshots[1].count}, CompletedToday: ${snapshots[2].count}');

      return {
        'today': snapshots[0].count ?? 0,
        'pending': snapshots[1].count ?? 0,
        'confirmed': snapshots[2].count ?? 0, // Mapping 'confirmed' state key to 'completedToday'
      };
    } catch (e) {
      debugPrint('Error getting appointment counts: $e');
      return {'today': 0, 'pending': 0, 'confirmed': 0};
    }
  }
}
