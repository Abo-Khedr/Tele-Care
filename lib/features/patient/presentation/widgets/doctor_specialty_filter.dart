import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/utils/specialty_dedup.dart';

class DoctorSpecialtyFilter extends StatelessWidget {
  final List<String> specialties;
  final String? selectedSpecialty;
  final ValueChanged<String?> onSelected;

  const DoctorSpecialtyFilter({
    super.key,
    required this.specialties,
    required this.selectedSpecialty,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final deduplicated = SpecialtyDedup.deduplicate(specialties);

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: deduplicated.length + 1,
        itemBuilder: (context, index) {
          final isAll = index == 0;
          final spec = isAll ? null : deduplicated[index - 1];
          final isSelected = selectedSpecialty == spec;
          final label = isAll ? context.tr('all') : context.trSpecialty(spec);

          return Padding(
            padding: const EdgeInsetsDirectional.only(end: 10),
            child: GestureDetector(
              onTap: () => onSelected(spec),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: AppColors.shadow.withValues(alpha: 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  label,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: isSelected ? AppColors.surface : AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

