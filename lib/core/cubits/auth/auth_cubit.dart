import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:tele_care/core/repositories/auth_repository.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _repo;
  AuthCubit(this._repo) : super(AuthInitial());

  // Call on app start — checks Firebase current user
  Future<void> checkAuthStatus() async {
    emit(AuthLoading());
    try {
      final firebaseUser = FirebaseAuth.instance.currentUser;
      if (firebaseUser == null) {
        emit(AuthUnauthenticated());
        return;
      }
      final user = await _repo.getCurrentUser(firebaseUser.uid);
      if (user == null) {
        emit(AuthUnauthenticated());
        return;
      }
      emit(AuthAuthenticated(user));
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(AuthLoading());
    try {
      final user = await _repo.signIn(email, password);
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(_mapFirebaseError(e));
    } catch (_) {
      emit(AuthError(
          messageEn: 'An error occurred. Please try again.',
          messageAr: 'حدث خطأ. حاول مرة أخرى.'));
    }
  }

  Future<void> registerPatient({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    emit(AuthLoading());
    try {
      final user = await _repo.registerPatient(
          name: name, email: email, password: password, phone: phone);
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(_mapFirebaseError(e));
    } catch (_) {
      emit(AuthError(
          messageEn: 'Registration failed. Please try again.',
          messageAr: 'فشل التسجيل. حاول مرة أخرى.'));
    }
  }

  Future<void> registerDoctor({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String doctorCode,
    required String specialization,
  }) async {
    // Step 1: validate code
    emit(AuthCodeValidating());
    try {
      final isValid = await _repo.validateDoctorCode(doctorCode);
      if (!isValid) {
        emit(AuthCodeInvalid());
        return;
      }
    } catch (_) {
      emit(AuthError(
          messageEn: 'Could not verify code. Check your connection.',
          messageAr: 'تعذر التحقق من الكود. تحقق من اتصالك.'));
      return;
    }

    // Step 2: register
    emit(AuthLoading());
    try {
      final user = await _repo.registerDoctor(
          name: name,
          email: email,
          password: password,
          phone: phone,
          doctorCode: doctorCode,
          specialization: specialization);
      emit(AuthAuthenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(_mapFirebaseError(e));
    } catch (_) {
      emit(AuthError(
          messageEn: 'Registration failed. Please try again.',
          messageAr: 'فشل التسجيل. حاول مرة أخرى.'));
    }
  }

  Future<void> resetPassword(String email) async {
    emit(AuthLoading());
    try {
      await _repo.resetPassword(email);
      emit(PasswordResetSent());
    } on FirebaseAuthException catch (e) {
      emit(_mapFirebaseError(e));
    } catch (_) {
      emit(AuthError(
          messageEn: 'An error occurred. Please try again.',
          messageAr: 'حدث خطأ. حاول مرة أخرى.'));
    }
  }

  /// Returns true on success, false on failure.
  /// On failure, the current state will be AuthError with errorMessage set.
  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(AuthLoading());
    try {
      await _repo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      emit(PasswordChanged());
      return true;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password') {
        emit(AuthError(
            messageEn: 'Current password is incorrect.',
            messageAr: 'كلمة المرور الحالية غير صحيحة.'));
      } else {
        emit(_mapFirebaseError(e));
      }
      return false;
    } catch (_) {
      emit(AuthError(
          messageEn: 'Failed to change password.',
          messageAr: 'فشل في تغيير كلمة المرور.'));
      return false;
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(AuthUnauthenticated());
  }

  Future<bool> updateProfileImage(File imageFile) async {
    final user = state.currentUser;
    if (user == null) return false;

    emit(AuthLoading());
    try {
      final imageUrl = await _repo.uploadProfileImage(user.uid, user.role, imageFile);
      await _repo.updateProfileData(user.uid, {'imageUrl': imageUrl});
      
      // Update local state
      final updatedUser = user.copyWith(imageUrl: imageUrl);
      emit(AuthAuthenticated(updatedUser));
      return true;
    } catch (e) {
      emit(AuthError(
        messageEn: 'Failed to upload image.',
        messageAr: 'فشل رفع الصورة.',
      ));
      return false;
    }
  }

  Future<void> reloadUser() async {
    await checkAuthStatus();
  }

  AuthError _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return AuthError(
            messageEn: 'No account found with this email.',
            messageAr: 'لا يوجد حساب بهذا البريد الإلكتروني.');
      case 'wrong-password':
        return AuthError(
            messageEn: 'Incorrect password.',
            messageAr: 'كلمة المرور غير صحيحة.');
      case 'email-already-in-use':
        return AuthError(
            messageEn: 'This email is already registered.',
            messageAr: 'هذا البريد الإلكتروني مسجل بالفعل.');
      case 'weak-password':
        return AuthError(
            messageEn: 'Password must be at least 6 characters.',
            messageAr: 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.');
      case 'invalid-email':
        return AuthError(
            messageEn: 'Invalid email address.',
            messageAr: 'البريد الإلكتروني غير صالح.');
      case 'too-many-requests':
        return AuthError(
            messageEn: 'Too many attempts. Please wait and try again.',
            messageAr: 'محاولات كثيرة. انتظر ثم حاول مرة أخرى.');
      case 'network-request-failed':
        return AuthError(
            messageEn: 'No internet connection.',
            messageAr: 'لا يوجد اتصال بالإنترنت.');
      default:
        return AuthError(
            messageEn: 'Authentication error: ${e.code}',
            messageAr: 'خطأ في المصادقة: ${e.code}');
    }
  }
}
