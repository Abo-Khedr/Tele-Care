import 'dart:io';

class UpdateProfileRequest {
  final String userId;
  final String name;
  final String phoneNumber;
  final String? gender;
  final DateTime? dateOfBirth;
  final File? imageFile;

  UpdateProfileRequest({
    required this.userId,
    required this.name,
    required this.phoneNumber,
    this.gender,
    this.dateOfBirth,
    this.imageFile,
  });
}
