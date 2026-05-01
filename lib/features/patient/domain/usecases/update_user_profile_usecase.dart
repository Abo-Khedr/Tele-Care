import 'package:tele_care/core/repositories/auth_repository.dart';

import '../models/update_profile_request.dart';

class UpdateUserProfileUseCase {
  final AuthRepository _authRepository;

  UpdateUserProfileUseCase({
    required AuthRepository authRepository,
  })  : _authRepository = authRepository;

  Future<void> call(UpdateProfileRequest request) async {
    // 1. Upload new image if provided
    String? imageUrl;
    if (request.imageFile != null) {
      imageUrl = await _authRepository.uploadProfileImage(request.userId, 'patient', request.imageFile!);
    }

    // 2. Prepare data for update
    final updateData = {
      'name': request.name,
      'phoneNumber': request.phoneNumber,
      if (request.gender != null) 'gender': request.gender,
      if (request.dateOfBirth != null) 'dateOfBirth': request.dateOfBirth,
      if (imageUrl != null) 'imageUrl': imageUrl,
    };

    // 3. Update Profile Data
    await _authRepository.updateProfileData(request.userId, updateData);
  }
}
