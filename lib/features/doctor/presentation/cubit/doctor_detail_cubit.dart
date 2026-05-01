import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/features/patient/domain/usecases/start_chat_usecase.dart';

import 'doctor_detail_state.dart';

class DoctorDetailCubit extends Cubit<DoctorDetailState> {
  final StartChatUseCase _startChatUseCase;

  DoctorDetailCubit({
    required StartChatUseCase startChatUseCase,
  })  : _startChatUseCase = startChatUseCase,
        super(DoctorDetailInitial());

  Future<void> startChat(Doctor doctor) async {
    emit(DoctorDetailLoading());
    try {
      final chatId = await _startChatUseCase(doctor);
      emit(DoctorDetailChatStarted(chatId));
    } catch (e) {
      emit(DoctorDetailError(e.toString()));
    }
  }
}
