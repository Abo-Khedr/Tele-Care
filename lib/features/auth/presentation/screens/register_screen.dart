import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tele_care/core/localization/app_localizations.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_state.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _doctorCodeController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  String? _selectedRole;
  String? _selectedSpecialty;
  List<String> _specialties = [];

  @override
  void initState() {
    super.initState();
    _fetchSpecialties();
  }

  Future<void> _fetchSpecialties() async {
    try {
      final snapshot = await FirebaseFirestore.instance.collection('specialties').get();
      setState(() {
        _specialties = snapshot.docs.map((doc) => doc.id).toList();
      });
    } catch (e) {
      debugPrint('Error fetching specialties: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get role from arguments
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String && _selectedRole == null) {
      _selectedRole = args;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _doctorCodeController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_selectedRole == 'doctor') {
        if (_selectedSpecialty == null) {
          _showError(context.tr('enter_specialty'));
          return;
        }
        context.read<AuthCubit>().registerDoctor(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              phone: _phoneController.text.trim(),
              doctorCode: _doctorCodeController.text.trim(),
              specialization: _selectedSpecialty!,
            );
      } else {
        context.read<AuthCubit>().registerPatient(
              name: _nameController.text.trim(),
              email: _emailController.text.trim(),
              password: _passwordController.text,
              phone: _phoneController.text.trim(),
            );
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDoctor = _selectedRole == 'doctor';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left, color: AppColors.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.tr('signup_now'),
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticated) {
            final role = state.currentUser?.role;
            if (role == 'doctor') {
              context.read<AuthCubit>().signOut();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(context.locale.languageCode == 'ar' 
                      ? 'تم إنشاء الحساب بنجاح. برجاء تسجيل الدخول' 
                      : 'Account created successfully. Please login'),
                  backgroundColor: AppColors.success,
                  behavior: SnackBarBehavior.floating,
                ),
              );
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
            } else {
              Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.patientHome, (route) => false);
            }
          }
          if (state is AuthError) {
            _showError(context.locale.languageCode == 'ar' ? state.messageAr : state.messageEn);
          }
          if (state is AuthCodeInvalid) {
            _showError(context.locale.languageCode == 'ar' ? 'كود تسجيل الطبيب غير صحيح أو تم استخدامه' : 'Invalid or already used doctor code');
          }
        },
        builder: (context, state) {
          final isLoading = state is AuthLoading || state is AuthCodeValidating;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Role Badge
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isDoctor ? Iconsax.user_tick : Iconsax.user,
                            size: 18,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isDoctor ? context.tr('doctor') : context.tr('patient'),
                            style: AppTextStyles.labelLarge.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  _buildTextField(
                    controller: _nameController,
                    label: context.tr('full_name'),
                    hint: context.tr('enter_full_name'),
                    icon: Iconsax.user,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 20),
                  
                  _buildTextField(
                    controller: _emailController,
                    label: context.tr('email'),
                    hint: context.tr('enter_email'),
                    icon: Iconsax.sms,
                    keyboardType: TextInputType.emailAddress,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: _phoneController,
                    label: context.tr('phone_number'),
                    hint: context.tr('enter_phone'),
                    icon: Iconsax.call,
                    keyboardType: TextInputType.phone,
                    isLoading: isLoading,
                  ),
                  const SizedBox(height: 20),

                  if (isDoctor) ...[
                    _buildSpecialtyDropdown(isLoading),
                    const SizedBox(height: 20),
                  ],

                  _buildTextField(
                    controller: _passwordController,
                    label: context.tr('password'),
                    hint: context.tr('enter_password'),
                    icon: Iconsax.lock,
                    isPassword: true,
                    isPasswordVisible: _isPasswordVisible,
                    isLoading: isLoading,
                    onTogglePassword: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                  ),
                  const SizedBox(height: 20),

                  _buildTextField(
                    controller: _confirmPasswordController,
                    label: context.tr('confirm_password'),
                    hint: context.tr('confirm_password_hint'),
                    icon: Iconsax.lock_1,
                    isPassword: true,
                    isPasswordVisible: _isConfirmPasswordVisible,
                    isLoading: isLoading,
                    onTogglePassword: () => setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible),
                  ),
                  const SizedBox(height: 20),
                  
                  if (isDoctor) ...[
                    _buildTextField(
                      controller: _doctorCodeController,
                      label: context.tr('invitation_code'),
                      hint: context.tr('enter_code_if_any'),
                      icon: Iconsax.verify,
                      isLoading: isLoading,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      context.tr('activation_hint'),
                      style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
                    ),
                  ],

                  const SizedBox(height: 40),
                  
                  _buildSubmitButton(isLoading),
                  
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        context.tr('already_have_account'),
                        style: AppTextStyles.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          context.tr('login'),
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSpecialtyDropdown(bool isLoading) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.tr('medical_specialty'),
          style: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedSpecialty,
          onChanged: isLoading ? null : (val) => setState(() => _selectedSpecialty = val),
          items: _specialties.map((s) => DropdownMenuItem(
            value: s,
            child: Text(context.trSpecialty(s)),
          )).toList(),
          decoration: InputDecoration(
            hintText: context.tr('enter_specialty'),
            prefixIcon: const Icon(Iconsax.health, color: AppColors.primary),
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
          validator: (value) => value == null ? context.tr('field_required') : null,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool isPasswordVisible = false,
    bool isLoading = false,
    VoidCallback? onTogglePassword,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          obscureText: isPassword && !isPasswordVisible,
          keyboardType: keyboardType,
          enabled: !isLoading,
          style: AppTextStyles.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.textHint),
            prefixIcon: Icon(icon, color: AppColors.primary),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      isPasswordVisible ? Iconsax.eye : Iconsax.eye_slash,
                      color: AppColors.textHint,
                    ),
                    onPressed: onTogglePassword,
                  )
                : null,
            filled: true,
            fillColor: AppColors.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(vertical: 18),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) return context.tr('field_required');
            if (isPassword && value.length < 6) return context.tr('password_too_short');
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildSubmitButton(bool isLoading) {
    return Container(
      height: 58,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: AppColors.primaryGradient,
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                context.tr('signup'),
                style: AppTextStyles.buttonLarge.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
              ),
      ),
    );
  }
}
