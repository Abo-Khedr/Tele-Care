import 'package:equatable/equatable.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';

class DoctorState extends Equatable {
  final Doctor? mainDoctor; // Keep for backwards compatibility
  final List<Doctor> allDoctors; // New: list of all doctors
  final List<String> specialties;
  final String? selectedSpecialty;
  final bool isLoading;
  final String? errorMessage;
  final String greetingMessage;

  const DoctorState({
    this.mainDoctor,
    this.allDoctors = const [],
    this.specialties = const [],
    this.selectedSpecialty,
    this.isLoading = false,
    this.errorMessage,
    this.greetingMessage = 'welcome_back',
  });

  DoctorState copyWith({
    Doctor? mainDoctor,
    List<Doctor>? allDoctors,
    List<String>? specialties,
    String? selectedSpecialty,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? greetingMessage,
    bool clearSpecialty = false,
  }) {
    return DoctorState(
      mainDoctor: mainDoctor ?? this.mainDoctor,
      allDoctors: allDoctors ?? this.allDoctors,
      specialties: specialties ?? this.specialties,
      selectedSpecialty: clearSpecialty ? null : (selectedSpecialty ?? this.selectedSpecialty),
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      greetingMessage: greetingMessage ?? this.greetingMessage,
    );
  }

  @override
  List<Object?> get props => [mainDoctor, allDoctors, specialties, selectedSpecialty, isLoading, errorMessage, greetingMessage];
}
