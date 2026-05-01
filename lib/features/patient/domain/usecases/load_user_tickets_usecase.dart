import 'package:tele_care/features/support/data/models/ticket_model.dart';
import 'package:tele_care/features/support/data/repositories/support_repository.dart';

class LoadUserTicketsUseCase {
  final SupportRepository _supportRepository;

  LoadUserTicketsUseCase({required SupportRepository supportRepository})
      : _supportRepository = supportRepository;

  Stream<List<TicketModel>> call(String userId) {
    return _supportRepository.getUserTickets(userId);
  }
}
