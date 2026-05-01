import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/theme/app_colors.dart';

class AppointmentReview extends StatelessWidget {
  final DateTime selectedDate;
  final TimeOfDay? selectedTime;
  final String selectedType;
  final TextEditingController notesController;

  const AppointmentReview({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.selectedType,
    required this.notesController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Notes Section
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.description, color: Colors.orange),
                  ),
                  SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('additional_notes'),
                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        context.tr('any_special_requests'),
                        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLightOf(context)),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 20),
              Text(
                context.tr('notes'),
                style: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              TextField(
                controller: notesController,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: context.tr('notes_hint'),
                  filled: true,
                  fillColor: AppColors.backgroundOf(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: AppTextStyles.bodyMedium,
              ),
            ],
          ),
        ),
        SizedBox(height: 20),
        
        // Summary Section
        Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('booking_summary_title'),
                style: AppTextStyles.titleSmall.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Text(
                DateFormat('EEEE, d MMMM yyyy', context.locale.languageCode).format(selectedDate),
                style: AppTextStyles.bodyLarge,
              ),
              SizedBox(height: 8),
              Text(
                selectedTime?.format(context) ?? '',
                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    selectedType == 'chat' ? Icons.chat_bubble_outline_rounded : Icons.videocam_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    selectedType == 'chat' ? context.tr('home_visit_type') : context.tr('clinic_visit_type'),
                    style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
