import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/patient/domain/models/create_ticket_request.dart';
import 'package:tele_care/features/patient/domain/usecases/create_ticket_usecase.dart';
import 'package:tele_care/features/patient/domain/usecases/get_current_user_usecase.dart';
import 'package:tele_care/features/patient/domain/usecases/load_user_tickets_usecase.dart';
import 'support_screen_state.dart';

class SupportScreenCubit extends Cubit<SupportScreenState> {
  final GetCurrentUserUseCase _getCurrentUserUseCase;
  final LoadUserTicketsUseCase _loadUserTicketsUseCase;
  final CreateTicketUseCase _createTicketUseCase;

  StreamSubscription? _ticketsSubscription;

  SupportScreenCubit({
    required GetCurrentUserUseCase getCurrentUserUseCase,
    required LoadUserTicketsUseCase loadUserTicketsUseCase,
    required CreateTicketUseCase createTicketUseCase,
  })  : _getCurrentUserUseCase = getCurrentUserUseCase,
        _loadUserTicketsUseCase = loadUserTicketsUseCase,
        _createTicketUseCase = createTicketUseCase,
        super(const SupportScreenState());

  Future<void> init() async {
    emit(state.copyWith(status: SupportScreenStatus.loading));
    try {
      final user = await _getCurrentUserUseCase();
      if (user != null) {
        _ticketsSubscription?.cancel();
        _ticketsSubscription = _loadUserTicketsUseCase(user.uid).listen(
          (tickets) {
            // Only change status to initial if we were in the first loading state
            // Otherwise, keep current status (like success or loading for submission)
            final newStatus = state.status == SupportScreenStatus.loading && state.tickets.isEmpty
                ? SupportScreenStatus.initial
                : state.status;
            emit(state.copyWith(status: newStatus, tickets: tickets));
          },
          onError: (error) {
            emit(state.copyWith(status: SupportScreenStatus.failure, errorMessage: error.toString()));
          },
        );
      } else {
        emit(state.copyWith(status: SupportScreenStatus.failure, errorMessage: 'User not authenticated'));
      }
    } catch (e) {
      emit(state.copyWith(status: SupportScreenStatus.failure, errorMessage: e.toString()));
    }
  }

  Future<void> submitTicket({
    required String subject,
    required String message,
    required String priority,
  }) async {
    emit(state.copyWith(status: SupportScreenStatus.loading, clearForm: false, switchToMyTickets: false));
    try {
      final user = await _getCurrentUserUseCase();
      if (user != null) {
        // Simple role deduction as per report (doctor logic is in AuthCubit usually, 
        // but here we can check user collection or just use 'patient' as it's the patient app)
        // In a more complex scenario, this would be a separate use case.
        final request = CreateTicketRequest(
          userId: user.uid,
          userName: user.name,
          userType: 'patient', // Support center from patient app is 'patient'
          subject: subject,
          message: message,
          priority: priority,
        );

        await _createTicketUseCase(request);
        emit(state.copyWith(
          status: SupportScreenStatus.success,
          clearForm: true,
          switchToMyTickets: true,
        ));
      } else {
        emit(state.copyWith(status: SupportScreenStatus.failure, errorMessage: 'User not authenticated'));
      }
    } catch (e) {
      emit(state.copyWith(status: SupportScreenStatus.failure, errorMessage: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _ticketsSubscription?.cancel();
    return super.close();
  }
}
