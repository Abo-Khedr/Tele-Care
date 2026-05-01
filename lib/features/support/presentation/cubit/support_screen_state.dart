import 'package:equatable/equatable.dart';
import 'package:tele_care/features/support/data/models/ticket_model.dart';

enum SupportScreenStatus { initial, loading, success, failure }

class SupportScreenState extends Equatable {
  final SupportScreenStatus status;
  final List<TicketModel> tickets;
  final String? errorMessage;
  final bool clearForm;
  final bool switchToMyTickets;

  const SupportScreenState({
    this.status = SupportScreenStatus.initial,
    this.tickets = const [],
    this.errorMessage,
    this.clearForm = false,
    this.switchToMyTickets = false,
  });

  SupportScreenState copyWith({
    SupportScreenStatus? status,
    List<TicketModel>? tickets,
    String? errorMessage,
    bool? clearForm,
    bool? switchToMyTickets,
  }) {
    return SupportScreenState(
      status: status ?? this.status,
      tickets: tickets ?? this.tickets,
      errorMessage: errorMessage ?? this.errorMessage,
      clearForm: clearForm ?? this.clearForm,
      switchToMyTickets: switchToMyTickets ?? this.switchToMyTickets,
    );
  }

  @override
  List<Object?> get props => [status, tickets, errorMessage, clearForm, switchToMyTickets];
}
