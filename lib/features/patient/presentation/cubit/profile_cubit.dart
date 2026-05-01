import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/services/profile_service.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final ProfileService _profileService;

  ProfileCubit(this._profileService) : super(const ProfileState());

  // Load user profile
  Future<void> loadUserProfile(String uid) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      final userProfile = await _profileService.getUserProfile(uid);
      emit(state.copyWith(userProfile: userProfile, isLoading: false));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  // Update user profile
  Future<bool> updateUserProfile({
    required String uid,
    required String name,
    required String phone,
    required String gender,
    required DateTime? dateOfBirth,
    File? imageFile,
  }) async {
    emit(state.copyWith(isLoading: true, clearError: true));

    try {
      String? imageUrl;
      if (imageFile != null) {
        imageUrl = await _profileService.uploadProfileImage(uid, imageFile);
      }

      final updatedUser = state.userProfile!.copyWith(
        name: name,
        phone: phone,
        gender: gender,
        dateOfBirth: dateOfBirth,
        imageUrl: imageUrl ?? state.userProfile!.imageUrl,
      );

      await _profileService.updateUserProfile(updatedUser);
      emit(state.copyWith(userProfile: updatedUser, isLoading: false));
      return true;
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
      return false;
    }
  }

  // Clear error message
  void clearError() {
    emit(state.copyWith(clearError: true));
  }
}
