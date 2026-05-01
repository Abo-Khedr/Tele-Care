import 'package:tele_care/core/models/app_user.dart';
import 'package:tele_care/core/repositories/auth_repository.dart';

class LoadUserProfileUseCase {
  final AuthRepository _authRepository;

  LoadUserProfileUseCase({required AuthRepository authRepository})
      : _authRepository = authRepository;

  Future<AppUser?> call(String uid) async {
    return await _authRepository.getCurrentUser(uid);
  }
}
