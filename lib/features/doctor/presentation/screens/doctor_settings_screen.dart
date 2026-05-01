import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_state.dart';
import '../../../../../cubits/language_cubit/language_cubit.dart';
import '../../../../../cubits/language_cubit/language_state.dart';
import '../../../../../widgets/custom_app_bar.dart';
import 'doctor_schedule_settings_screen.dart';

class DoctorSettingsScreen extends StatelessWidget {
  const DoctorSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        title: context.tr('settings'),
        showBackButton: false,
      ),
      body: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final user = authState.currentUser;
          if (user == null) return const Center(child: CircularProgressIndicator());

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            children: [
              // --- Clinic & Schedule ---
              _buildSectionHeader(context.tr('clinic_and_schedule_management')),
              _buildSettingsGroup([
                _buildSettingItem(
                  icon: Iconsax.calendar_2,
                  title: context.tr('working_hours_settings'),
                  subtitle: context.tr('manage_your_daily_availability'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const DoctorScheduleSettingsScreen()),
                    );
                  },
                ),
              ]),

              const SizedBox(height: 24),
              // --- Account & Security ---
              _buildSectionHeader(context.tr('account_and_security')),
              _buildSettingsGroup([
                _buildSettingItem(
                  icon: Iconsax.lock,
                  title: context.tr('change_password'),
                  subtitle: context.tr('update_your_login_credentials'),
                  onTap: () => Navigator.pushNamed(context, '/change-password'),
                ),
                _buildSettingItem(
                  icon: Iconsax.user_edit,
                  title: context.tr('edit_profile'),
                  subtitle: context.tr('update_your_personal_info'),
                  onTap: () => Navigator.pushNamed(context, '/edit-doctor-profile'),
                ),
              ]),

              /* // Language Settings disabled
              const SizedBox(height: 24),
              // --- App Settings ---
              _buildSectionHeader(context.tr('app_settings')),
              _buildSettingsGroup([
                BlocBuilder<LanguageCubit, LanguageState>(
                  builder: (context, langState) {
                    final isArabic = langState.locale.languageCode == 'ar';
                    return _buildSettingItem(
                      icon: Iconsax.global,
                      title: context.tr('language'),
                      onTap: () => _showLanguageDialog(context, langState.locale.languageCode),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isArabic ? 'العربية' : 'English',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ]), */

              const SizedBox(height: 32),
              // --- Danger Zone ---
              _buildSettingsGroup([
                _buildSettingItem(
                  icon: Iconsax.logout,
                  title: context.tr('logout'),
                  isDestructive: true,
                  onTap: () => _showLogoutDialog(context),
                ),
              ]),
              
              const SizedBox(height: 40),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(right: 8, bottom: 12, left: 8),
      child: Text(
        title,
        style: AppTextStyles.titleMedium.copyWith(
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          letterSpacing: -0.5,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: items.asMap().entries.map((entry) {
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              entry.value,
              if (!isLast)
                Divider(
                  height: 1,
                  indent: 60,
                  endIndent: 20,
                  color: Colors.grey.withValues(alpha: 0.08),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.error : AppColors.primary;

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: AppTextStyles.labelLarge.copyWith(
          fontWeight: FontWeight.w700,
          color: isDestructive ? AppColors.error : AppColors.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            )
          : null,
      trailing: trailing ??
          Icon(
            Iconsax.arrow_left_2,
            size: 16,
            color: Colors.grey.shade400,
          ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          context.tr('logout'),
          textAlign: TextAlign.center,
          style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(
          context.tr('logout_confirmation'),
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('cancel'), style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthCubit>().signOut();
              Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: Text(context.tr('logout')),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context, String currentCode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  context.tr('language'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              ListTile(
                title: const Text('العربية'),
                trailing: currentCode == 'ar' ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () async {
                  await context.setLocale(const Locale('ar'));
                  if (!context.mounted) return;
                  context.read<LanguageCubit>().changeLanguage('ar');
                  Navigator.pop(bottomSheetContext);
                },
              ),
              ListTile(
                title: const Text('English'),
                trailing: currentCode == 'en' ? const Icon(Icons.check, color: AppColors.primary) : null,
                onTap: () async {
                  await context.setLocale(const Locale('en'));
                  if (!context.mounted) return;
                  context.read<LanguageCubit>().changeLanguage('en');
                  Navigator.pop(bottomSheetContext);
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
