import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:tele_care/core/models/app_user.dart';
import '../../../../../core/theme/app_colors.dart';

class ProfileInfoCard extends StatelessWidget {
  final AppUser user;

  const ProfileInfoCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow(context, Icons.person_outline_rounded, 'الاسم الكامل', user.name),
          Divider(height: 30, color: AppColors.border),
          _buildInfoRow(context, Icons.email_outlined, 'البريد الإلكتروني', user.email),
          Divider(height: 30, color: AppColors.border),
          _buildInfoRow(context, Icons.phone_outlined, 'رقم الهاتف', user.phoneNumber ?? 'غير محدد'),
          Divider(height: 30, color: AppColors.border),
          _buildInfoRow(
            context,
            user.gender == 'Male' ? Icons.male : Icons.female,
            'الجنس',
            user.gender == 'Male' ? 'ذكر' : (user.gender == 'Female' ? 'أنثى' : 'غير محدد'),
          ),
          Divider(height: 30, color: AppColors.border),
            _buildInfoRow(context, Icons.calendar_today_outlined, 'تاريخ الميلاد', 
            user.dateOfBirth != null
                ? DateFormat('d MMMM yyyy', 'ar').format(user.dateOfBirth!)
                : 'غير محدد',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
