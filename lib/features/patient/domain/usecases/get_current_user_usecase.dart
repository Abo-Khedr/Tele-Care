import 'package:tele_care/core/models/app_user.dart';
import 'package:tele_care/core/repositories/auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GetCurrentUserUseCase {
  final AuthRepository _authRepository;

  GetCurrentUserUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<AppUser?> call() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser != null) {
      return await _authRepository.getCurrentUser(firebaseUser.uid);
    }
    return null;
  }
}
