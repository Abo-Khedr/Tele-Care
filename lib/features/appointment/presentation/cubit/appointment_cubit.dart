import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/features/appointment/data/repositories/appointment_repository.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'appointment_state.dart';

class AppointmentCubit extends Cubit<AppointmentState> {
  final AppointmentRepository _appointmentRepository;
  StreamSubscription? _appointmentSubscription;

  AppointmentCubit({required AppointmentRepository appointmentRepository})
      : _appointmentRepository = appointmentRepository,
        super(const AppointmentState());

  @override
  Future<void> close() {
    _appointmentSubscription?.cancel();
    return super.close();
  }

  void subscribeToAppointments(String uid, bool isPatient) {
    _appointmentSubscription?.cancel();
    
    final stream = isPatient 
        ? _appointmentRepository.getPatientAppointments(uid)
        : _appointmentRepository.getDoctorAppointments(uid);
        
    _appointmentSubscription = stream.listen((appointments) {
      // Sort locally to ensure consistency
      final sortedAppointments = List<Appointment>.from(appointments);
      sortedAppointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
      
      emit(state.copyWith(
        appointments: sortedAppointments,
        isLoading: false,
      ));
    });
  }

  Future<void> loadAppointmentsPaged({
    required String uid,
    required bool isPatient,
    bool? isUpcoming,
  }) async {
    try {
      emit(state.copyWith(
        isLoading: true,
        errorMessage: null,
        currentIsUpcoming: isUpcoming,
      ));

      final snapshot = await _appointmentRepository.fetchAppointmentsPaged(
        field: isPatient ? 'patientUid' : 'doctorUid',
        uid: uid,
        limit: 10,
        isUpcoming: isUpcoming,
      );

      final appointments = snapshot.docs.map((doc) => Appointment.fromFirestore(doc)).toList();
      
      // Sort locally to avoid index dependency
      if (isUpcoming == true) {
        appointments.sort((a, b) => a.dateTime.compareTo(b.dateTime)); // Earliest first
      } else {
        appointments.sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Newest first
      }

      emit(state.copyWith(
        isLoading: false,
        appointments: appointments,
        lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
        hasMore: snapshot.docs.length == 10,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> loadMoreAppointments({
    required String uid,
    required bool isPatient,
  }) async {
    if (state.isLoadingMore || !state.hasMore || state.lastDocument == null) return;

    try {
      emit(state.copyWith(isLoadingMore: true));

      final snapshot = await _appointmentRepository.fetchAppointmentsPaged(
        field: isPatient ? 'patientUid' : 'doctorUid',
        uid: uid,
        limit: 10,
        lastDocument: state.lastDocument,
        isUpcoming: state.currentIsUpcoming,
      );

      final newAppointments = snapshot.docs.map((doc) => Appointment.fromFirestore(doc)).toList();
      final allAppointments = [...state.appointments, ...newAppointments];

      // Sort locally to avoid index dependency
      if (state.currentIsUpcoming == true) {
        allAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime)); // Earliest first
      } else {
        allAppointments.sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Newest first
      }

      emit(state.copyWith(
        isLoadingMore: false,
        appointments: allAppointments,
        lastDocument: snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
        hasMore: snapshot.docs.length == 10,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoadingMore: false,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<bool> createAppointment({
    required String patientUid,
    required String doctorId,
    required DateTime dateTime,
    required String doctorName,
    required String doctorSpecialization,
    required String patientName,
    String? notes,
    String? type,
    String? videoCallUrl,
  }) async {
    try {
      // Validate availability again right before creating to prevent race conditions
      final isAvailable = await _appointmentRepository.isTimeSlotAvailable(doctorId, dateTime);
      if (!isAvailable) {
        throw Exception('This time slot is no longer available. Please choose another time.');
      }

      final appointment = Appointment(
        id: '',
        patientUid: patientUid,
        doctorUid: doctorId,
        patientName: patientName,
        doctorName: doctorName,
        doctorSpecialization: doctorSpecialization,
        dateTime: dateTime,
        status: 'pending',
        notes: notes ?? '',
        type: type ?? 'video',
        videoCallUrl: videoCallUrl,
        createdAt: DateTime.now(),
      );

      await _appointmentRepository.createAppointment(appointment);
      return true;
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
      return false;
    }
  }

  Future<void> cancelAppointment(String appointmentId, {String? reason}) async {
    try {
      await _appointmentRepository.updateAppointmentStatus(appointmentId, 'cancelled', notes: reason);
      
      final updatedAppointments = state.appointments.map((a) {
        if (a.id == appointmentId) {
          return a.copyWith(status: 'cancelled');
        }
        return a;
      }).toList();

      emit(state.copyWith(appointments: updatedAppointments));
    } catch (e) {
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> confirmAppointment(String appointmentId) async {
    try {
      debugPrint('DEBUG: Confirming appointment $appointmentId');
      // Find the appointment to check its type
      final appointment = state.appointments.firstWhere((a) => a.id == appointmentId);
      
      String? videoUrl;
      if (appointment.type.toLowerCase().contains('video') || appointment.type.contains('فيديو')) {
        // Generate a unique Jitsi meet link using the appointment ID
        // Added parameters to bypass prejoin page and deep linking prompts
        videoUrl = 'https://meet.jit.si/TeleCare_${appointmentId.replaceAll('-', '')}?config.disableDeepLinking=true#config.prejoinPageEnabled=false&config.disableDeepLinking=true';
    }

      await _appointmentRepository.updateAppointmentStatus(
        appointmentId, 
        'confirmed',
        videoCallUrl: videoUrl,
      );

      final updatedAppointments = state.appointments.map((a) {
        if (a.id == appointmentId) {
          return a.copyWith(
            status: 'confirmed',
            videoCallUrl: videoUrl,
          );
        }
        return a;
      }).toList();
      
      emit(state.copyWith(
        appointments: updatedAppointments,
        successMessage: 'appointment_accepted_success',
      ));
      debugPrint('DEBUG: Appointment $appointmentId confirmed successfully');
    } catch (e) {
      debugPrint('ERROR: Failed to confirm appointment: $e');
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> rejectAppointment(String appointmentId) async {
    try {
      debugPrint('DEBUG: Rejecting appointment $appointmentId');
      await _appointmentRepository.updateAppointmentStatus(appointmentId, 'rejected');
      final updatedAppointments = state.appointments.map((a) {
        if (a.id == appointmentId) return a.copyWith(status: 'rejected');
        return a;
      }).toList();
      emit(state.copyWith(
        appointments: updatedAppointments,
        successMessage: 'appointment_rejected_success',
      ));
      debugPrint('DEBUG: Appointment $appointmentId rejected successfully');
    } catch (e) {
      debugPrint('ERROR: Failed to reject appointment: $e');
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> completeAppointment(String appointmentId) async {
    try {
      debugPrint('DEBUG: Completing appointment $appointmentId');
      await _appointmentRepository.updateAppointmentStatus(appointmentId, 'completed', isCallActive: false);
      final updatedAppointments = state.appointments.map((a) {
        if (a.id == appointmentId) return a.copyWith(status: 'completed', isCallActive: false);
        return a;
      }).toList();
      emit(state.copyWith(
        appointments: updatedAppointments,
        successMessage: 'appointment_completed_success',
      ));
      debugPrint('DEBUG: Appointment $appointmentId completed successfully');
    } catch (e) {
      debugPrint('ERROR: Failed to complete appointment: $e');
      emit(state.copyWith(errorMessage: e.toString()));
    }
  }

  Future<void> toggleCallStatus(String appointmentId, bool isActive) async {
    try {
      await _appointmentRepository.updateAppointmentStatus(
        appointmentId,
        null, // Don't change status
        isCallActive: isActive,
      );
      
      final updatedAppointments = state.appointments.map((a) {
        if (a.id == appointmentId) return a.copyWith(isCallActive: isActive);
        return a;
      }).toList();
      
      emit(state.copyWith(appointments: updatedAppointments));
    } catch (e) {
      debugPrint('Error toggling call status: $e');
    }
  }

  void clearMessages() {
    emit(state.copyWith(errorMessage: null));
  }

  Future<List<TimeOfDay>> getAvailableTimeSlots(Doctor doctor, DateTime date) async {
    final bookedAppointments = await _appointmentRepository.getDoctorAppointmentsForDate(doctor.id, date);
    final bookedTimes = bookedAppointments.map((a) => TimeOfDay.fromDateTime(a.dateTime)).toList();

    if (!doctor.workingDays.contains(date.weekday)) {
      return [];
    }

    final startParts = doctor.scheduleStartTime.split(':');
    final endParts = doctor.scheduleEndTime.split(':');
    
    final startHour = int.parse(startParts[0]);
    final endHour = int.parse(endParts[0]);

    List<TimeOfDay> slots = [];
    for (int h = startHour; h < endHour; h++) {
      final slot1 = TimeOfDay(hour: h, minute: 0);
      final slot2 = TimeOfDay(hour: h, minute: 30);
      
      if (!bookedTimes.any((t) => t.hour == slot1.hour && t.minute == slot1.minute)) {
        slots.add(slot1);
      }
      if (!bookedTimes.any((t) => t.hour == slot2.hour && t.minute == slot2.minute)) {
        slots.add(slot2);
      }
    }

    return slots;
  }

  Future<void> getAppointmentCounts(String doctorUid) async {
    try {
      final counts = await _appointmentRepository.getAppointmentCounts(doctorUid);
      emit(state.copyWith(
        todayCount: counts['today'] ?? 0,
        pendingCount: counts['pending'] ?? 0,
        confirmedCount: counts['confirmed'] ?? 0,
      ));
    } catch (e) {
      debugPrint('Error getting appointment counts: $e');
    }
  }
}

