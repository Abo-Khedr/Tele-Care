import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/patient/domain/usecases/update_user_profile_usecase.dart';
import 'package:tele_care/features/patient/domain/models/update_profile_request.dart';
import 'edit_patient_profile_state.dart';

class EditPatientProfileCubit extends Cubit<EditPatientProfileState> {
  final UpdateUserProfileUseCase _updateUserProfileUseCase;

  EditPatientProfileCubit({
    required UpdateUserProfileUseCase updateUserProfileUseCase,
  })  : _updateUserProfileUseCase = updateUserProfileUseCase,
        super(EditPatientProfileInitial());

  Future<void> saveProfile(UpdateProfileRequest request) async {
    emit(EditPatientProfileLoading());
    try {
      await _updateUserProfileUseCase(request);
      emit(const EditPatientProfileSuccess('profile_updated_success'));
    } catch (e) {
      emit(EditPatientProfileError(e.toString()));
    }
  }
}
