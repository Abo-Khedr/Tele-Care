import 'package:easy_localization/easy_localization.dart';
import 'package:iconsax/iconsax.dart';

import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:tele_care/widgets/custom_app_bar.dart';
import '../screens/edit_doctor_profile_screen.dart';
import '../screens/doctor_schedule_settings_screen.dart';
class DoctorProfileTab extends StatelessWidget {
  const DoctorProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          final doctor = state.mainDoctor;

          if (doctor == null) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Iconsax.user_remove, size: 64, color: AppColors.textHint),
                  const SizedBox(height: 16),
                  Text(context.tr('no_data_found'), style: AppTextStyles.bodyLarge),
                  TextButton(
                    onPressed: () {
                      final uid = context.read<AuthCubit>().state.currentUser?.uid;
                      if (uid != null) context.read<DoctorCubit>().loadDoctorForDashboard(uid);
                    },
                    child: Text(context.tr('retry')),
                  ),
                ],
              ),
            );
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(context, doctor)),
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 8),
                    const SizedBox(height: 32),
                    _buildSection(
                      context,
                      title: context.tr('about_me'),
                      icon: Iconsax.user_tag,
                      content: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: AppColors.softShadow,
                        ),
                        child: Text(
                          doctor.description.isNotEmpty ? doctor.description : context.tr('no_description_added'),
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildSection(
                      context,
                      title: context.tr('contact_info'),
                      icon: Iconsax.call_calling,
                      content: _buildInfoCard([
                        _buildModernInfoRow(context, Iconsax.sms, context.tr('email'), doctor.email, Colors.blue),
                        _buildDivider(),
                        _buildModernInfoRow(context, Iconsax.call, context.tr('phone_number'), doctor.phone, Colors.green),
                      ]),
                    ),
                    const SizedBox(height: 24),
                    _buildSection(
                      context,
                      title: context.tr('clinic_info'),
                      icon: Iconsax.hospital,
                      content: _buildInfoCard([
                        _buildModernInfoRow(context, Iconsax.location, context.tr('address'), doctor.location, Colors.redAccent),
                        _buildDivider(),
                        _buildModernInfoRow(context, Iconsax.wallet_money, context.tr('consultation_fee'), '${doctor.price?.toStringAsFixed(0) ?? "0"} ${context.tr("price_currency")}', Colors.teal),
                      ]),
                    ),
                    const SizedBox(height: 32),
                    _buildSection(
                      context,
                      title: context.tr('settings'),
                      icon: Iconsax.setting_2,
                      content: _buildInfoCard([
                        _buildActionRow(context, Iconsax.hospital, context.tr('professional_info_settings'), Colors.orange, onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const DoctorScheduleSettingsScreen()));
                        }),
                        _buildDivider(),
                        _buildActionRow(context, Iconsax.lock, context.tr('change_password'), Colors.purple, onTap: () {
                          Navigator.pushNamed(context, AppRoutes.changePassword);
                        }),
                        _buildDivider(),
                        _buildActionRow(context, Iconsax.logout, context.tr('logout'), AppColors.error, onTap: () => _showLogoutDialog(context)),
                      ]),
                    ),
                    const SizedBox(height: 100),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, dynamic doctor) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('profile'),
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w900,
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const EditDoctorProfileScreen()));
                },
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Iconsax.edit_2, color: AppColors.surface, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface.withValues(alpha: 0.3), width: 3),
            ),
            child: CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.surface.withValues(alpha: 0.2),
              backgroundImage: doctor.imageUrl != null && doctor.imageUrl.isNotEmpty ? NetworkImage(doctor.imageUrl) : null,
              child: doctor.imageUrl == null || doctor.imageUrl.isEmpty
                  ? Text(
                      _getInitials(doctor.name),
                      style: AppTextStyles.headlineLarge.copyWith(color: AppColors.surface, fontWeight: FontWeight.w900),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            doctor.name,
            style: AppTextStyles.headlineSmall.copyWith(color: AppColors.surface, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.tr(doctor.specialization),
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.surface, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(BuildContext context, {required String title, required IconData icon, required Widget content}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 12),
          child: Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(title, style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        content,
      ],
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildModernInfoRow(BuildContext context, IconData icon, String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(
                  value.isNotEmpty ? value : context.tr('not_specified'),
                  style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionRow(BuildContext context, IconData icon, String title, Color color, {required VoidCallback onTap}) {
    final isDestructive = color == AppColors.error;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title, 
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isDestructive ? AppColors.error : AppColors.textPrimary,
                )
              ),
            ),
            Icon(
              context.locale.languageCode == 'ar' ? Iconsax.arrow_left_2 : Iconsax.arrow_right_3, 
              size: 16, 
              color: AppColors.textLight
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, indent: 60, endIndent: 20, color: AppColors.border.withValues(alpha: 0.5));
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(context.tr('logout'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(context.tr('logout_confirmation')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(context.tr('cancel'), style: const TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              await context.read<AuthCubit>().signOut();
              if (context.mounted) {
                Navigator.pushNamedAndRemoveUntil(context, AppRoutes.roleSelection, (route) => false);
              }
            },
            child: Text(context.tr('logout'), style: const TextStyle(color: AppColors.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'D';
    List<String> nameParts = name.trim().split(' ');
    String first = nameParts.first[0].toUpperCase();
    String last = nameParts.length > 1 ? nameParts.last[0].toUpperCase() : '';
    return '$first$last';
  }
}
