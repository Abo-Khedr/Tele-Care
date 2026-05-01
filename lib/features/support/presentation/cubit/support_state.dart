import 'package:tele_care/features/support/data/models/ticket_model.dart';

abstract class SupportState {}

class SupportInitial extends SupportState {}

class SupportLoading extends SupportState {}

class SupportSuccess extends SupportState {
  final String message;
  SupportSuccess(this.message);
}

class SupportFailure extends SupportState {
  final String error;
  SupportFailure(this.error);
}

class UserTicketsLoaded extends SupportState {
  final List<TicketModel> tickets;
  UserTicketsLoaded(this.tickets);
}
