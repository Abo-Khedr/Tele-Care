import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/support/data/models/ticket_model.dart';
import 'package:tele_care/features/support/data/repositories/support_repository.dart';
import 'support_state.dart';

class SupportCubit extends Cubit<SupportState> {
  final SupportRepository _repository;
  StreamSubscription<List<TicketModel>>? _ticketsSubscription;

  SupportCubit(this._repository) : super(SupportInitial());

  Future<void> createTicket(String userId, String userName, String userType, String subject, String message, String priority) async {
    emit(SupportLoading());
    try {
      final newTicket = TicketModel(
        id: '', // Will be generated in repository
        userId: userId,
        userName: userName,
        userType: userType,
        subject: subject,
        message: message,
        status: 'open',
        priority: priority,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await _repository.createTicket(newTicket);
      emit(SupportSuccess('Ticket created successfully'));
    } catch (e) {
      emit(SupportFailure(e.toString()));
    }
  }

  void loadUserTickets(String userId) {
    emit(SupportLoading());
    _ticketsSubscription?.cancel();
    _ticketsSubscription = _repository.getUserTickets(userId).listen(
      (tickets) {
        emit(UserTicketsLoaded(tickets));
      },
      onError: (error) {
        emit(SupportFailure(error.toString()));
      },
    );
  }

  @override
  Future<void> close() {
    _ticketsSubscription?.cancel();
    return super.close();
  }
}
