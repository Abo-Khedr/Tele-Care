import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/announcement.dart';

class AnnouncementRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream of active announcements for mobile app
  Stream<List<Announcement>> getActiveAnnouncementsStream() {
    return _firestore
        .collection('announcements')
        .where('isActive', isEqualTo: true)
        // .orderBy('createdAt', descending: true) // Commented out to potentially fix missing index issue
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Announcement.fromFirestore(doc))
          .where((announcement) => announcement.shouldDisplay)
          .toList();
    });
  }
}
