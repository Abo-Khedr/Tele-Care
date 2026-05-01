import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

class PatientProfileForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final String? selectedGender;
  final DateTime? selectedDate;
  final ValueChanged<String?> onGenderChanged;
  final VoidCallback onDateTap;

  const PatientProfileForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.selectedGender,
    required this.selectedDate,
    required this.onGenderChanged,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildField(
            label: context.tr('full_name'),
            child: _buildTextField(
              controller: nameController,
              hint: context.tr('full_name'),
              icon: Iconsax.user,
              validator: (value) => value!.isEmpty ? context.tr('please_enter_name') : null,
            ),
          ),
          const SizedBox(height: 24),
          
          _buildField(
            label: context.tr('phone_number'),
            child: _buildTextField(
              controller: phoneController,
              hint: context.tr('phone_number'),
              icon: Iconsax.call,
              keyboardType: TextInputType.phone,
            ),
          ),
          const SizedBox(height: 24),
          
          _buildField(
            label: context.tr('gender'),
            child: _buildDropdownField(context),
          ),
          const SizedBox(height: 24),
          
          _buildField(
            label: context.tr('birth_date'),
            child: _buildDateField(context),
          ),
        ],
      ),
    );
  }

  Widget _buildField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            label,
            style: AppTextStyles.labelLarge.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.8),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        child,
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        decoration: _inputDecoration(hint, icon),
      ),
    );
  }

  Widget _buildDropdownField(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        initialValue: selectedGender,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        decoration: _inputDecoration(context.tr('gender'), Iconsax.people),
        items: [
          DropdownMenuItem(
            value: 'male', 
            child: Text(context.tr('male'), style: const TextStyle(color: AppColors.textPrimary)),
          ),
          DropdownMenuItem(
            value: 'female', 
            child: Text(context.tr('female'), style: const TextStyle(color: AppColors.textPrimary)),
          ),
        ],
        onChanged: onGenderChanged,
        icon: const Icon(Iconsax.arrow_down_1, size: 18, color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildDateField(BuildContext context) {
    final locale = context.locale.languageCode;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onDateTap,
        borderRadius: BorderRadius.circular(16),
        child: InputDecorator(
          decoration: _inputDecoration(context.tr('choose_date'), Iconsax.calendar),
          child: Text(
            selectedDate != null
                ? DateFormat('d MMMM yyyy', locale).format(selectedDate!)
                : context.tr('choose_date'),
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: selectedDate != null ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, size: 20, color: AppColors.primary),
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade100, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Colors.grey.shade100, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.error, width: 1),
      ),
    );
  }
}

