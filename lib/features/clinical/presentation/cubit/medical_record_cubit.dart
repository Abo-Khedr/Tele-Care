import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/clinical/data/models/medical_record_model.dart';
import 'package:tele_care/features/clinical/data/repositories/medical_record_repository.dart';
import 'medical_record_state.dart';

class MedicalRecordCubit extends Cubit<MedicalRecordState> {
  final MedicalRecordRepository _repository;

  MedicalRecordCubit(this._repository) : super(const MedicalRecordState());

  void loadMedicalRecord(String patientId, String doctorId) {
    emit(state.copyWith(isLoading: true));
    _repository.getMedicalRecord(patientId, doctorId).listen(
      (record) {
        emit(state.copyWith(isLoading: false, currentRecord: record));
      },
      onError: (e) {
        emit(state.copyWith(isLoading: false, errorMessage: 'تعذر جلب السجل الطبي. يرجى المحاولة لاحقاً.'));
      },
    );
  }

  Future<void> createOrUpdateRecord({
    required String patientId,
    required String doctorId,
    required String specialization,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      emit(state.copyWith(isLoading: true));
      if (state.currentRecord == null) {
        final newRecord = MedicalRecord(
          id: '',
          patientId: patientId,
          doctorId: doctorId,
          specialization: specialization,
          createdAt: DateTime.now(),
          metadata: metadata ?? {},
        );
        await _repository.createMedicalRecord(newRecord);
      } else {
        await _repository.updateMetadata(state.currentRecord!.id, metadata ?? {});
      }
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'حدث خطأ أثناء حفظ السجل. الرجاء التحقق من الاتصال بالإنترنت.'));
    }
  }

  Future<void> addVisit(MedicalVisit visit) async {
    if (state.currentRecord == null) return;
    try {
      emit(state.copyWith(isLoading: true));
      await _repository.addVisit(state.currentRecord!.id, visit);
      emit(state.copyWith(isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, errorMessage: 'حدث خطأ أثناء إضافة الزيارة. الرجاء المحاولة مرة أخرى.'));
    }
  }
}
