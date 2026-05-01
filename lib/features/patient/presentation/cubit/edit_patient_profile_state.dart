import 'package:equatable/equatable.dart';

abstract class EditPatientProfileState extends Equatable {
  const EditPatientProfileState();

  @override
  List<Object?> get props => [];
}

class EditPatientProfileInitial extends EditPatientProfileState {}

class EditPatientProfileLoading extends EditPatientProfileState {}

class EditPatientProfileSuccess extends EditPatientProfileState {
  final String message;

  const EditPatientProfileSuccess(this.message);

  @override
  List<Object> get props => [message];
}

class EditPatientProfileError extends EditPatientProfileState {
  final String message;

  const EditPatientProfileError(this.message);

  @override
  List<Object> get props => [message];
}
