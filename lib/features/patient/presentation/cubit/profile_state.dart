import 'package:equatable/equatable.dart';
import 'package:tele_care/core/models/app_user.dart';

class ProfileState extends Equatable {
  final AppUser? userProfile;
  final bool isLoading;
  final String? errorMessage;

  const ProfileState({
    this.userProfile,
    this.isLoading = false,
    this.errorMessage,
  });

  ProfileState copyWith({
    AppUser? userProfile,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ProfileState(
      userProfile: userProfile ?? this.userProfile,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [userProfile, isLoading, errorMessage];
}
