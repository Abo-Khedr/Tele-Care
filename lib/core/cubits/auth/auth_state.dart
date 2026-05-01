import 'package:firebase_auth/firebase_auth.dart';
import 'package:tele_care/core/models/app_user.dart';

abstract class AuthState {
  // Allow screens like ChangePasswordScreen to read errorMessage generically
  String? get errorMessage => null;

  AppUser? get currentUser => null;
  User? get currentFirebaseUser => FirebaseAuth.instance.currentUser;
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final AppUser user;
  AuthAuthenticated(this.user);

  @override
  AppUser? get currentUser => user;
}

class AuthUnauthenticated extends AuthState {}

class AuthError extends AuthState {
  final String messageEn;
  final String messageAr;
  AuthError({required this.messageEn, required this.messageAr});

  @override
  String get errorMessage => messageEn;
}

class AuthCodeValidating extends AuthState {}

class AuthCodeInvalid extends AuthState {}

class PasswordResetSent extends AuthState {}

class PasswordChanged extends AuthState {}
