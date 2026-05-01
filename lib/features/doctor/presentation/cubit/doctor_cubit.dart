import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/doctor/data/repositories/doctor_repository.dart';
import '../../../../core/utils/specialty_utils.dart';
import 'doctor_state.dart';

class DoctorCubit extends Cubit<DoctorState> {
  final DoctorRepository _doctorRepository;
  StreamSubscription? _doctorStreamSubscription;

  DoctorCubit(this._doctorRepository) : super(DoctorState(specialties: SpecialtyUtils.defaultSpecialties)) {
    // We don't load a specific doctor here anymore, 
    // it will be called by the dashboard with the specific UID
    _initAllDoctorsListener(); // Listen to all doctors
    _initSpecialtiesListener(); // Listen to specialties
    _updateGreetingMessage();
    // Update greeting every minute to stay accurate
    Timer.periodic(Duration(minutes: 1), (timer) => _updateGreetingMessage());
  }

  void selectSpecialty(String? specialty) {
    if (state.selectedSpecialty == specialty) {
      emit(state.copyWith(clearSpecialty: true)); // Deselect if already selected
    } else {
      emit(state.copyWith(selectedSpecialty: specialty));
    }
  }

  StreamSubscription? _specialtiesSubscription;

  void _initSpecialtiesListener() {
    _specialtiesSubscription = _doctorRepository.getSpecialtiesStream().listen(
      (specialties) {
        if (specialties.isEmpty) {
          emit(state.copyWith(specialties: SpecialtyUtils.defaultSpecialties));
        } else {
          emit(state.copyWith(specialties: specialties));
        }
      },
    );
  }

  void _updateGreetingMessage() {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour >= 5 && hour < 12) {
      greeting = 'good_morning';
    } else if (hour >= 12 && hour < 17) {
      greeting = 'good_afternoon';
    } else {
      greeting = 'good_evening';
    }
    
    if (state.greetingMessage != greeting) {
      emit(state.copyWith(greetingMessage: greeting));
    }
  }

  void _initDoctorStreamListener(String uid) {
    _doctorStreamSubscription?.cancel();
    _doctorStreamSubscription = _doctorRepository.getDoctorStream(uid).listen((doctor) {
      emit(state.copyWith(mainDoctor: doctor));
    });
  }

  StreamSubscription? _allDoctorsSubscription;

  // Listen to all doctors (for patient view)
  void _initAllDoctorsListener() {
    debugPrint('DEBUG: Initializing all doctors listener...');
    _allDoctorsSubscription = _doctorRepository.getAllDoctorsStream().listen(
      (doctors) {
        debugPrint('DEBUG: DoctorCubit received ${doctors.length} doctors');
        emit(state.copyWith(allDoctors: doctors));
      },
      onError: (error) {
        debugPrint('DEBUG: Error in DoctorCubit all doctors listener: $error');
      },
    );
  }


  // Manual refresh for data
  Future<void> refreshDoctors() async {
    _initAllDoctorsListener();
    _initSpecialtiesListener();
  }

  // Load specific doctor data for their dashboard
  Future<void> loadDoctorForDashboard(String uid) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final doctor = await _doctorRepository.getDoctorById(uid);
      _initDoctorStreamListener(uid); // Start listening for changes to this specific doctor

      emit(state.copyWith(mainDoctor: doctor, isLoading: false));
    } catch (e) {
      debugPrint('Error loading doctor for dashboard: $e');
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'فشل في تحميل بيانات الطبيب',
      ));
    }
  }

  // Load main doctor data (kept for patient view compatibility)
  Future<void> loadMainDoctor() async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final doctor = await _doctorRepository.getMainDoctor();
      emit(state.copyWith(mainDoctor: doctor, isLoading: false));
    } catch (e) {
      debugPrint('Error loading main doctor: $e');
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'فشل في تحميل بيانات الطبيب',
      ));
    }
  }

  // Update doctor information
  Future<bool> updateDoctorInfo(String doctorId, Map<String, dynamic> data) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      await _doctorRepository.updateDoctor(doctorId, data);
      emit(state.copyWith(isLoading: false));
      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'فشل في تحديث بيانات الطبيب',
      ));
      return false;
    }
  }

  // Get doctor info for display (excluding email for patients)
  Map<String, String> getDoctorInfoForPatient() {
    if (state.mainDoctor == null) return {};

    return {
      'name': state.mainDoctor!.name,
      'phone': state.mainDoctor!.phone,
      'specialization': state.mainDoctor!.specialization,
      'experience': state.mainDoctor!.experience,
      'description': state.mainDoctor!.description,
      'imageUrl': state.mainDoctor!.imageUrl,
    };
  }

  // Update doctor profile (including image upload if provided)
  Future<bool> updateDoctorProfile({
    String? name,
    String? specialization,
    String? experience,
    String? description,
    String? phone,
    String? workingHours,
    double? price,
    String? location,
    List<int>? workingDays,
    String? scheduleStartTime,
    String? scheduleEndTime,
    int? appointmentDuration,
    File? imageFile,
  }) async {
    if (state.mainDoctor == null) {
      emit(state.copyWith(errorMessage: 'لا يوجد طبيب لتحديثه'));
      return false;
    }

    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      String? imageUrl;

      // Upload image if provided
      if (imageFile != null) {
        imageUrl = await _doctorRepository.uploadDoctorImage(state.mainDoctor!.id, imageFile);
      }

      // Prepare update data using new values or falling back to existing ones
      final updateData = {
        'name': name ?? state.mainDoctor!.name,
        'specialization': specialization ?? state.mainDoctor!.specialization,
        'experience': experience ?? state.mainDoctor!.experience,
        'description': description ?? state.mainDoctor!.description,
        'phone': phone ?? state.mainDoctor!.phone,
        'workingHours': workingHours ?? state.mainDoctor!.workingHours,
        'price': price ?? state.mainDoctor!.price,
        'location': location ?? state.mainDoctor!.location,
        'workingDays': workingDays ?? state.mainDoctor!.workingDays,
        'scheduleStartTime': scheduleStartTime ?? state.mainDoctor!.scheduleStartTime,
        'scheduleEndTime': scheduleEndTime ?? state.mainDoctor!.scheduleEndTime,
        'appointmentDuration': appointmentDuration ?? state.mainDoctor!.appointmentDuration,
      };

      // Add imageUrl if uploaded
      if (imageUrl != null) {
        updateData['imageUrl'] = imageUrl;
      }

      // Update in Firestore
      await _doctorRepository.updateDoctor(state.mainDoctor!.id, updateData);

      emit(state.copyWith(isLoading: false));
      return true;
    } catch (e) {
      debugPrint('Error updating doctor profile: $e');
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'فشل في تحديث الملف الشخصي',
      ));
      return false;
    }
  }

  // Clear error message
  void clearError() {
    emit(state.copyWith(clearError: true));
  }

  @override
  Future<void> close() {
    _doctorStreamSubscription?.cancel();
    _allDoctorsSubscription?.cancel();
    _specialtiesSubscription?.cancel();
    return super.close();
  }
}
