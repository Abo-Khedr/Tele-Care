import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import 'profile_text_field.dart';
import '../../../../../core/theme/app_colors.dart';

class DoctorProfileForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController specializationController;
  final TextEditingController experienceController;
  final TextEditingController phoneController;
  final TextEditingController locationController;
  final TextEditingController bioController;
  final TextEditingController priceController;

  const DoctorProfileForm({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.specializationController,
    required this.experienceController,
    required this.phoneController,
    required this.locationController,
    required this.bioController,
    required this.priceController,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          _buildCard(
            title: context.tr('basic_info'),
            icon: Iconsax.user,
            children: [
              ProfileTextField(
                controller: nameController,
                label: context.tr('full_name'),
                icon: Iconsax.user,
                validator: (value) =>
                    value?.trim().isEmpty ?? true ? context.tr('please_enter_name') : null,
              ),
              const SizedBox(height: 20),
              _buildSpecialtyDropdown(context),
              const SizedBox(height: 20),
              ProfileTextField(
                controller: experienceController,
                label: context.tr('experience'),
                icon: Iconsax.medal_star,
                validator: (value) =>
                    value?.trim().isEmpty ?? true ? context.tr('please_enter_experience') : null,
              ),
              const SizedBox(height: 20),
              ProfileTextField(
                controller: bioController,
                label: context.tr('about_me'),
                icon: Iconsax.user_tag,
                maxLines: 4,
                validator: (value) =>
                    value?.trim().isEmpty ?? true ? context.tr('please_enter_bio') : null,
              ),
            ],
          ),
          


          const SizedBox(height: 24),
          
          _buildCard(
            title: context.tr('contact_and_location'),
            icon: Iconsax.call,
            children: [
              ProfileTextField(
                controller: phoneController,
                label: context.tr('phone_number'),
                icon: Iconsax.call,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value?.trim().isEmpty ?? true ? context.tr('please_enter_phone') : null,
              ),
              const SizedBox(height: 20),
              ProfileTextField(
                controller: locationController,
                label: context.tr('address'),
                icon: Iconsax.location,
                validator: (value) =>
                    value?.trim().isEmpty ?? true ? context.tr('please_enter_address') : null,
              ),
              const SizedBox(height: 20),
              _buildEmailField(context),
            ],
          ),
          
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.labelMedium.copyWith(
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    );
  }



  Widget _buildSpecialtyDropdown(BuildContext context) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        final List<String> specialties = List.from(state.specialties);
        final currentSpecialty = specializationController.text;

        if (currentSpecialty.isNotEmpty && !specialties.contains(currentSpecialty)) {
          specialties.add(currentSpecialty);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const Icon(Icons.local_hospital, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    context.tr('specialization'),
                    style: AppTextStyles.labelMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: currentSpecialty.isEmpty ? null : currentSpecialty,
              items: specialties.map((s) => DropdownMenuItem(
                value: s,
                child: Text(context.tr(s), style: AppTextStyles.bodyMedium),
              )).toList(),
              onChanged: (value) {
                if (value != null) {
                  specializationController.text = value;
                }
              },
              validator: (value) =>
                  value?.trim().isEmpty ?? true ? context.tr('please_choose_specialty') : null,
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade200, width: 1.5),
                ),
              ),
            ),
          ],
        );
      },
    );
  }



  Widget _buildEmailField(BuildContext context) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        final email = state.mainDoctor?.email ?? '';
        return ProfileTextField(
          controller: TextEditingController(text: email),
          label: context.tr('email'),
          icon: Iconsax.sms,
          enabled: false,
        );
      },
    );
  }
}
