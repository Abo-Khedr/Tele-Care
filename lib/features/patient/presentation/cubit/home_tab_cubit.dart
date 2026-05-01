import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'home_tab_state.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart' as doc_state;
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart' as appt_state;
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';

class HomeTabCubit extends Cubit<HomeTabState> {
  final DoctorCubit _doctorCubit;
  final AppointmentCubit _appointmentCubit;
  final AuthCubit _authCubit;

  StreamSubscription? _doctorSub;
  StreamSubscription? _appointmentSub;

  HomeTabCubit({
    required DoctorCubit doctorCubit,
    required AppointmentCubit appointmentCubit,
    required AuthCubit authCubit,
  })  : _doctorCubit = doctorCubit,
        _appointmentCubit = appointmentCubit,
        _authCubit = authCubit,
        super(const HomeTabState());

  void init() {
    _doctorSub = _doctorCubit.stream.listen(_onDoctorStateChanged);
    _appointmentSub = _appointmentCubit.stream.listen(_onAppointmentStateChanged);

    _refreshAll();
  }

  void _refreshAll() {
    final user = _authCubit.state.currentUser;
    if (user != null) {
      _doctorCubit.loadMainDoctor();
      _appointmentCubit.loadAppointmentsPaged(uid: user.uid, isPatient: true, isUpcoming: true);
    }
  }

  void _onDoctorStateChanged(doc_state.DoctorState state) {
    emit(this.state.copyWith(
      doctors: state.allDoctors,
      filteredDoctors: _applyFilters(state.allDoctors, this.state.searchQuery, this.state.selectedSpecialization),
      status: state.isLoading ? HomeTabStatus.loading : HomeTabStatus.success,
    ));
  }

  void _onAppointmentStateChanged(appt_state.AppointmentState state) {
    final next = state.appointments.isNotEmpty ? state.appointments.first : null;
    emit(this.state.copyWithNextAppt(nextAppointment: next));
  }

  void updateSearch(String query) {
    emit(state.copyWith(
      searchQuery: query,
      filteredDoctors: _applyFilters(state.doctors, query, state.selectedSpecialization),
    ));
  }

  void updateSpecialization(String? spec) {
    emit(state.copyWith(
      selectedSpecialization: spec,
      filteredDoctors: _applyFilters(state.doctors, state.searchQuery, spec),
    ));
  }

  void updateBannerIndex(int index) {
    emit(state.copyWith(currentBannerIndex: index));
  }

  List<Doctor> _applyFilters(List<Doctor> doctors, String query, String? spec) {
    return doctors.where((d) {
      final matchesQuery = d.name.toLowerCase().contains(query.toLowerCase()) ||
          d.specialization.toLowerCase().contains(query.toLowerCase());
      final matchesSpec = spec == null || d.specialization == spec;
      return matchesQuery && matchesSpec;
    }).toList();
  }

  @override
  Future<void> close() {
    _doctorSub?.cancel();
    _appointmentSub?.cancel();
    return super.close();
  }
}
