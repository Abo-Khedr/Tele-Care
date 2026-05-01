import 'package:equatable/equatable.dart';

abstract class DoctorDetailState extends Equatable {
  const DoctorDetailState();

  @override
  List<Object> get props => [];
}

class DoctorDetailInitial extends DoctorDetailState {}

class DoctorDetailLoading extends DoctorDetailState {}

class DoctorDetailChatStarted extends DoctorDetailState {
  final String chatId;

  const DoctorDetailChatStarted(this.chatId);

  @override
  List<Object> get props => [chatId];
}

class DoctorDetailError extends DoctorDetailState {
  final String message;

  const DoctorDetailError(this.message);

  @override
  List<Object> get props => [message];
}
