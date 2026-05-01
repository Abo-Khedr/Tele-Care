import 'package:equatable/equatable.dart';
import 'package:tele_care/core/models/app_user.dart';

abstract class PatientProfileState extends Equatable {
  const PatientProfileState();

  @override
  List<Object?> get props => [];
}

class PatientProfileInitial extends PatientProfileState {}

class PatientProfileLoading extends PatientProfileState {}

class PatientProfileLoaded extends PatientProfileState {
  final AppUser user;

  const PatientProfileLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class PatientProfileError extends PatientProfileState {
  final String message;

  const PatientProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

class PatientProfileSignOutSuccess extends PatientProfileState {}
