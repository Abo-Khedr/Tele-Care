import 'package:equatable/equatable.dart';
import 'package:tele_care/features/clinical/data/models/medical_record_model.dart';

class MedicalRecordState extends Equatable {
  final bool isLoading;
  final String? errorMessage;
  final MedicalRecord? currentRecord;

  const MedicalRecordState({
    this.isLoading = false,
    this.errorMessage,
    this.currentRecord,
  });

  MedicalRecordState copyWith({
    bool? isLoading,
    String? errorMessage,
    MedicalRecord? currentRecord,
    bool clearError = false,
  }) {
    return MedicalRecordState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      currentRecord: currentRecord ?? this.currentRecord,
    );
  }

  @override
  List<Object?> get props => [isLoading, errorMessage, currentRecord];
}
