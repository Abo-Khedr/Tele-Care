import 'package:tele_care/features/support/data/models/ticket_model.dart';
import 'package:tele_care/features/support/data/repositories/support_repository.dart';
import '../models/create_ticket_request.dart';

class CreateTicketUseCase {
  final SupportRepository _supportRepository;

  CreateTicketUseCase({required SupportRepository supportRepository})
      : _supportRepository = supportRepository;

  Future<void> call(CreateTicketRequest request) async {
    final ticket = TicketModel(
      id: '', // Will be generated in repository
      userId: request.userId,
      userName: request.userName,
      userType: request.userType,
      subject: request.subject,
      message: request.message,
      status: 'open',
      priority: request.priority,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _supportRepository.createTicket(ticket);
  }
}
