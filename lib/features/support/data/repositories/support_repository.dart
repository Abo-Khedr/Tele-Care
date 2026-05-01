import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/ticket_model.dart';

class SupportRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new support ticket
  Future<void> createTicket(TicketModel ticket) async {
    try {
      // Use the ID generated in the model or generate a new one if empty, 
      // but usually we want Firestore to generate ID or use a specific one.
      // Better approach: allow Firestore to generate ID if not provided, or set it.
      
      final docRef = _firestore.collection('support_tickets').doc();
      final newTicket = TicketModel(
        id: docRef.id,
        userId: ticket.userId,
        userName: ticket.userName,
        userType: ticket.userType,
        subject: ticket.subject,
        message: ticket.message,
        status: 'open',
        priority: ticket.priority,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await docRef.set(newTicket.toMap());
    } catch (e) {
      throw Exception('Failed to create ticket: $e');
    }
  }

  // Get tickets for a specific user (Patient or Doctor)
  Stream<List<TicketModel>> getUserTickets(String userId) {
    return _firestore
        .collection('support_tickets')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TicketModel.fromFirestore(doc))
          .toList();
    });
  }

  // Get ALL tickets (For Admin App mostly, but good to have prepared)
  Stream<List<TicketModel>> getAllTickets() {
    return _firestore
        .collection('support_tickets')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TicketModel.fromFirestore(doc))
          .toList();
    });
  }
}
