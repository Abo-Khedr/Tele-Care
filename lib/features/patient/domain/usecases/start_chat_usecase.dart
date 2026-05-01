import 'package:firebase_auth/firebase_auth.dart';
import 'package:tele_care/features/chat/data/repositories/chat_repository.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/core/repositories/auth_repository.dart';


class StartChatUseCase {
  final AuthRepository _authRepository;
  final ChatRepository _chatRepository;

  StartChatUseCase({
    required AuthRepository authRepository,
    required ChatRepository chatRepository,
  })  : _authRepository = authRepository,
        _chatRepository = chatRepository;

  Future<String> call(Doctor doctor) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw Exception('User not authenticated');
    }

    final appUser = await _authRepository.getCurrentUser(user.uid);
    if (appUser == null) {
      throw Exception('User data not found');
    }

    return await _chatRepository.createOrGetChat(
      currentUserId: appUser.uid,
      otherUserId: doctor.id,
      patientId: appUser.uid,
      doctorId: doctor.id,
      patientName: appUser.name,
      doctorName: doctor.name,
      patientImage: appUser.imageUrl,
      doctorImage: doctor.imageUrl,
    );
  }
}
