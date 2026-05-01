import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'patient_home_state.dart';

class PatientHomeCubit extends Cubit<PatientHomeState> {
  final AuthCubit _authCubit;
  final AppointmentCubit _appointmentCubit;

  PatientHomeCubit({
    required AuthCubit authCubit,
    required AppointmentCubit appointmentCubit,
    int initialIndex = 0,
  })  : _authCubit = authCubit,
        _appointmentCubit = appointmentCubit,
        super(PatientHomeState(selectedIndex: initialIndex));

  void init() {
    final user = _authCubit.state.currentFirebaseUser;
    if (user != null) {
      emit(state.copyWith(isInitializing: true));
      
      // Coordinate initial data loading
      _appointmentCubit.loadAppointmentsPaged(
        uid: user.uid,
        isPatient: true,
        isUpcoming: true,
      );
      
      emit(state.copyWith(isInitializing: false));
    }
  }

  void selectTab(int index) {
    emit(state.copyWith(selectedIndex: index));
    if (index == 1) {
      final user = _authCubit.state.currentFirebaseUser;
      if (user != null) {
        _appointmentCubit.loadAppointmentsPaged(
          uid: user.uid,
          isPatient: true,
          isUpcoming: true, // Default to upcoming when switching
        );
      }
    }
  }
}
