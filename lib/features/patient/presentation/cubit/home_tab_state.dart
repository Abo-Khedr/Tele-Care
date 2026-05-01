import 'package:equatable/equatable.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';

enum HomeTabStatus { initial, loading, success, failure }

class HomeTabState extends Equatable {
  final HomeTabStatus status;
  final List<Doctor> doctors;
  final List<Doctor> filteredDoctors;
  final Appointment? nextAppointment;
  final int currentBannerIndex;
  final String? errorMessage;
  final String searchQuery;
  final String? selectedSpecialization;

  const HomeTabState({
    this.status = HomeTabStatus.initial,
    this.doctors = const [],
    this.filteredDoctors = const [],
    this.nextAppointment,
    this.currentBannerIndex = 0,
    this.errorMessage,
    this.searchQuery = '',
    this.selectedSpecialization,
  });

  HomeTabState copyWith({
    HomeTabStatus? status,
    List<Doctor>? doctors,
    List<Doctor>? filteredDoctors,
    Appointment? nextAppointment,
    int? currentBannerIndex,
    String? errorMessage,
    String? searchQuery,
    String? selectedSpecialization,
  }) {
    return HomeTabState(
      status: status ?? this.status,
      doctors: doctors ?? this.doctors,
      filteredDoctors: filteredDoctors ?? this.filteredDoctors,
      nextAppointment: nextAppointment, // Note: Allow null if specifically passed
      currentBannerIndex: currentBannerIndex ?? this.currentBannerIndex,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSpecialization: selectedSpecialization ?? this.selectedSpecialization,
    );
  }

  // Helper to copy and keep nextAppointment if not provided
  HomeTabState copyWithNextAppt({
    HomeTabStatus? status,
    List<Doctor>? doctors,
    List<Doctor>? filteredDoctors,
    Appointment? nextAppointment,
    int? currentBannerIndex,
    String? errorMessage,
    String? searchQuery,
    String? selectedSpecialization,
  }) {
    return HomeTabState(
      status: status ?? this.status,
      doctors: doctors ?? this.doctors,
      filteredDoctors: filteredDoctors ?? this.filteredDoctors,
      nextAppointment: nextAppointment ?? this.nextAppointment,
      currentBannerIndex: currentBannerIndex ?? this.currentBannerIndex,
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedSpecialization: selectedSpecialization ?? this.selectedSpecialization,
    );
  }

  @override
  List<Object?> get props => [
        status,
        doctors,
        filteredDoctors,
        nextAppointment,
        currentBannerIndex,
        errorMessage,
        searchQuery,
        selectedSpecialization,
      ];
}
