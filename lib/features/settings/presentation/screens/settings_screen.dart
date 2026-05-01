import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../cubits/theme_cubit/theme_cubit.dart';
import '../../../../cubits/theme_cubit/theme_state.dart';
import '../../../../cubits/language_cubit/language_cubit.dart';
import '../../../../cubits/language_cubit/language_state.dart';
import '../../../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settings'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Theme Section
          _buildSectionHeader(context, context.tr('general_settings')),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, state) {
              final isDark = state.themeMode == ThemeMode.dark;
              return SwitchListTile(
                title: Text(context.tr('dark_mode')),
                subtitle: Text(context.tr('dark_mode_subtitle')),
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                value: isDark,
                onChanged: (value) {
                  context.read<ThemeCubit>().toggleTheme(value);
                },
              );
            },
          ),
          
          const Divider(),
          
          /* // Language Section Disabled
          BlocBuilder<LanguageCubit, LanguageState>(
            builder: (context, state) {
              final isArabic = state.locale.languageCode == 'ar';
              return ListTile(
                title: Text(context.tr('language')),
                subtitle: Text(isArabic ? 'العربية' : 'English'),
                leading: const Icon(Icons.language),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => _showLanguageDialog(context, state.locale.languageCode),
              );
            },
          ),
          
          const Divider(), */
          
          
          // About
          _buildSectionHeader(context, context.tr('about_app')),
          ListTile(
            title: Text(context.tr('privacy_policy')),
            leading: const Icon(Icons.privacy_tip_outlined),
            onTap: () {},
          ),
          ListTile(
            title: Text(context.tr('contact_us')),
            leading: const Icon(Icons.contact_support_outlined),
            onTap: () {},
          ),
           ListTile(
            title: Text(context.tr('version')),
            leading: const Icon(Icons.info_outline),
            trailing: const Text('1.0.0', style: TextStyle(color: Colors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
      child: Text(
        title,
        style: TextStyle(
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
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

