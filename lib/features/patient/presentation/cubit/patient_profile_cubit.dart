import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/patient/domain/usecases/get_current_user_usecase.dart';
import 'package:tele_care/features/patient/domain/usecases/load_user_profile_usecase.dart';
import 'package:tele_care/features/patient/domain/usecases/sign_out_usecase.dart';
import 'patient_profile_state.dart';

class PatientProfileCubit extends Cubit<PatientProfileState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LoadUserProfileUseCase _loadUserProfileUseCase;
  final SignOutUseCase _signOutUseCase;

  PatientProfileCubit({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required LoadUserProfileUseCase loadUserProfileUseCase,
    required SignOutUseCase signOutUseCase,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _loadUserProfileUseCase = loadUserProfileUseCase,
        _signOutUseCase = signOutUseCase,
        super(PatientProfileInitial());

  Future<void> init() async {
    emit(PatientProfileLoading());
    try {
      final user = await _getCurrentUserUseCase();
      if (user != null) {
        final profile = await _loadUserProfileUseCase(user.uid);
        if (profile != null) {
          emit(PatientProfileLoaded(profile));
        } else {
          emit(const PatientProfileError('user_profile_not_found'));
        }
      } else {
        emit(const PatientProfileError('user_not_authenticated'));
      }
    } catch (e) {
      emit(PatientProfileError(e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      await _signOutUseCase();
      emit(PatientProfileSignOutSuccess());
    } catch (e) {
      emit(PatientProfileError(e.toString()));
    }
  }
}
