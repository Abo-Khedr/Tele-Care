class CreateTicketRequest {
  final String userId;
  final String userName;
  final String userType;
  final String subject;
  final String message;
  final String priority;

  CreateTicketRequest({
    required this.userId,
    required this.userName,
    required this.userType,
    required this.subject,
    required this.message,
    required this.priority,
  });
}
