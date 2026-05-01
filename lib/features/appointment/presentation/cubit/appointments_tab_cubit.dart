import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart' as appt_state;
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'appointments_tab_state.dart';

class AppointmentsTabCubit extends Cubit<AppointmentsTabState> {
  final AuthCubit _authCubit;
  final AppointmentCubit _appointmentCubit;
  StreamSubscription? _appointmentSubscription;

  AppointmentsTabCubit({
    required AuthCubit authCubit,
    required AppointmentCubit appointmentCubit,
  })  : _authCubit = authCubit,
        _appointmentCubit = appointmentCubit,
        super(const AppointmentsTabState());

  void init() {
    _appointmentSubscription?.cancel();
    _appointmentSubscription = _appointmentCubit.stream.listen(_onAppointmentStatusChanged);
    
    refresh();
  }

  void _onAppointmentStatusChanged(appt_state.AppointmentState state) {
    // Current counts logic
    final now = DateTime.now();
    final upcomingCount = state.appointments.where((a) => a.dateTime.isAfter(now)).length;
    final pastCount = state.appointments.where((a) => a.dateTime.isBefore(now)).length;

    emit(this.state.copyWith(
      appointments: state.appointments,
      isLoadingMore: state.isLoadingMore,
      hasMore: state.hasMore,
      status: state.isLoading ? AppointmentsTabStatus.loading : AppointmentsTabStatus.success,
      errorMessage: state.errorMessage,
      upcomingCount: upcomingCount,
      pastCount: pastCount,
    ));
  }

  void selectTab(int index) {
    if (state.selectedTab == index) return;
    emit(state.copyWith(selectedTab: index));
    _loadAppointments();
  }

  Future<void> _loadAppointments() async {
    final user = _authCubit.state.currentUser;
    if (user != null) {
      await _appointmentCubit.loadAppointmentsPaged(
        uid: user.uid,
        isPatient: true,
        isUpcoming: state.selectedTab == 0,
      );
    }
  }

  void loadMore() {
    final user = _authCubit.state.currentUser;
    if (user != null) {
      _appointmentCubit.loadMoreAppointments(
        uid: user.uid,
        isPatient: true,
      );
    }
  }

  Future<void> refresh() async {
    await _loadAppointments();
  }

  void cancelAppointment(String appointmentId, {String? reason}) {
    _appointmentCubit.cancelAppointment(appointmentId, reason: reason);
  }

  @override
  Future<void> close() {
    _appointmentSubscription?.cancel();
    return super.close();
  }
}
