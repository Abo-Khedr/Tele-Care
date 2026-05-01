import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';

class AppointmentTypeSelector extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onTypeSelected;

  const AppointmentTypeSelector({
    super.key,
    required this.selectedType,
    required this.onTypeSelected,
  });

  @override
  Widget build(BuildContext context) {
    final types = [
      {'key': 'video', 'icon': Icons.videocam_rounded, 'label': 'clinic_visit_type', 'desc': 'video_consultation_desc'},
      {'key': 'chat', 'icon': Icons.chat_bubble_outline_rounded, 'label': 'home_visit_type', 'desc': 'text_consultation_desc'},
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.medical_services, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('choose_type'),
                    style: AppTextStyles.titleSmall,
                  ),
                  Text(
                    context.tr('choose_type_subtitle'),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLightOf(context)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: types.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final type = types[index];
              final typeKey = type['key'] as String;
              final icon = type['icon'] as IconData;
              final label = type['label'] as String;
              final desc = type['desc'] as String;
              final isSelected = selectedType == typeKey;

              return InkWell(
                onTap: () => onTypeSelected(typeKey),
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isSelected 
                            ? AppColors.primary.withValues(alpha: 0.15)
                            : AppColors.backgroundOf(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          icon,
                          color: isSelected ? AppColors.primary : AppColors.textLight,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr(label),
                              style: AppTextStyles.labelLarge.copyWith(
                                color: isSelected ? AppColors.primary : AppColors.textPrimaryOf(context),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr(desc),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textLightOf(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        const Icon(Icons.check_circle, color: AppColors.primary, size: 24),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
