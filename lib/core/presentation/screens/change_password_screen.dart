// import 'package:tele_care/shared/constants/app_colors.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
// import '../../shared/widgets/custom_text_field.dart';
// import '../../shared/widgets/primary_button.dart';
// import '../../shared/constants/app_colors.dart';
// import '../../shared/constants/app_text_styles.dart';
// import '../../shared/constants/app_dimensions.dart';

// class ChangePasswordScreen extends StatefulWidget {
//   const ChangePasswordScreen({super.key});

//   @override
//   State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
// }

// class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _currentPasswordController = TextEditingController();
//   final _newPasswordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();
  
//   bool _obscureCurrentPassword = true;
//   bool _obscureNewPassword = true;
//   bool _obscureConfirmPassword = true;
//   bool _isLoading = false;

//   @override
//   void dispose() {
//     _currentPasswordController.dispose();
//     _newPasswordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   Future<void> _changePassword() async {
//     if (!_formKey.currentState!.validate()) {
//       return;
//     }

//     setState(() {
//       _isLoading = true;
//     });

//     final authCubit = context.read<AuthCubit>();
    
//     final success = await authCubit.changePassword(
//       currentPassword: _currentPasswordController.text.trim(),
//       newPassword: _newPasswordController.text.trim(),
//     );

//     setState(() {
//       _isLoading = false;
//     });

//     if (success && mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('تم تغيير كلمة المرور بنجاح'),
//           backgroundColor: AppColors.success,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
//           ),
//         ),
//       );
//       Navigator.pop(context);
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(authCubit.state.errorMessage ?? 'فشل في تغيير كلمة المرور'),
//           backgroundColor: AppColors.error,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
//           ),
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: TextDirection.rtl,
//       child: Scaffold(
//         backgroundColor: AppColors.backgroundLight,
//         body: Column(
//           children: [
//             // Header
//             Container(
//               width: double.infinity,
//               padding: EdgeInsets.only(
//                 top: MediaQuery.of(context).padding.top + AppDimensions.paddingMedium,
//                 bottom: AppDimensions.paddingLarge,
//                 left: AppDimensions.paddingLarge,
//                 right: AppDimensions.paddingLarge,
//               ),
//               decoration: BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: AlignmentDirectional.topStart,
//                   end: AlignmentDirectional.bottomEnd,
//                   colors: [
//                     AppColors.primary,
//                     AppColors.primary.withValues(alpha: 0.8),
//                   ],
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'تغيير كلمة المرور',
//                     style: AppTextStyles.heading2.copyWith(
//                       color: AppColors.surface,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: Icon(Icons.arrow_forward_ios, color: AppColors.surface),
//                   ),
//                 ],
//               ),
//             ),

//             Expanded(
//               child: SingleChildScrollView(
//                 padding: EdgeInsets.all(AppDimensions.paddingLarge),
//                 child: Form(
//                   key: _formKey,
//                   child: Column(
//                     children: [
//                       // Info Card
//                       Container(
//                         padding: EdgeInsets.all(AppDimensions.paddingMedium),
//                         decoration: BoxDecoration(
//                           color: AppColors.primary.withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
//                           border: Border.all(
//                             color: AppColors.primary.withValues(alpha: 0.3),
//                           ),
//                         ),
//                         child: Row(
//                           children: [
//                             Icon(
//                               Icons.info_outline,
//                               color: AppColors.primary,
//                               size: AppDimensions.iconMedium,
//                             ),
//                             SizedBox(width: AppDimensions.spacingMedium),
//                             Expanded(
//                               child: Text(
//                                 'يجب أن تحتوي كلمة المرور الجديدة على 6 أحرف على الأقل',
//                                 style: AppTextStyles.bodySmall.copyWith(
//                                   color: AppColors.primary,
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: AppDimensions.spacingXLarge),

//                       // Current Password Field
//                       CustomTextField(
//                         controller: _currentPasswordController,
//                         label: 'كلمة المرور الحالية',
//                         hint: 'أدخل كلمة المرور الحالية',
//                         prefixIcon: Icons.lock_outline,
//                         obscureText: _obscureCurrentPassword,
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscureCurrentPassword
//                                 ? Icons.visibility_off_outlined
//                                 : Icons.visibility_outlined,
//                             color: AppColors.textSecondary,
//                             size: AppDimensions.iconMedium,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscureCurrentPassword = !_obscureCurrentPassword;
//                             });
//                           },
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'الرجاء إدخال كلمة المرور الحالية';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: AppDimensions.spacingMedium),

//                       // New Password Field
//                       CustomTextField(
//                         controller: _newPasswordController,
//                         label: 'كلمة المرور الجديدة',
//                         hint: 'أدخل كلمة المرور الجديدة',
//                         prefixIcon: Icons.lock_reset,
//                         obscureText: _obscureNewPassword,
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscureNewPassword
//                                 ? Icons.visibility_off_outlined
//                                 : Icons.visibility_outlined,
//                             color: AppColors.textSecondary,
//                             size: AppDimensions.iconMedium,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscureNewPassword = !_obscureNewPassword;
//                             });
//                           },
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'الرجاء إدخال كلمة المرور الجديدة';
//                           }
//                           if (value.length < 6) {
//                             return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: AppDimensions.spacingMedium),

//                       // Confirm Password Field
//                       CustomTextField(
//                         controller: _confirmPasswordController,
//                         label: 'تأكيد كلمة المرور',
//                         hint: 'أعد إدخال كلمة المرور الجديدة',
//                         prefixIcon: Icons.lock_clock,
//                         obscureText: _obscureConfirmPassword,
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscureConfirmPassword
//                                 ? Icons.visibility_off_outlined
//                                 : Icons.visibility_outlined,
//                             color: AppColors.textSecondary,
//                             size: AppDimensions.iconMedium,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscureConfirmPassword = !_obscureConfirmPassword;
//                             });
//                           },
//                         ),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'الرجاء تأكيد كلمة المرور';
//                           }
//                           if (value != _newPasswordController.text) {
//                             return 'كلمتا المرور غير متطابقتين';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: AppDimensions.spacingXLarge * 1.5),

//                       // Change Password Button
//                       PrimaryButton(
//                         text: 'تغيير كلمة المرور',
//                         onPressed: _changePassword,
//                         isLoading: _isLoading,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
