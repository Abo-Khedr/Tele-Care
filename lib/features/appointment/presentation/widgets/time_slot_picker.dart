import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/theme/app_colors.dart';

class TimeSlotPicker extends StatelessWidget {
  final List<TimeOfDay> availableTimeSlots;
  final TimeOfDay? selectedTime;
  final bool isLoading;
  final bool isScheduleNotSet;
  final ValueChanged<TimeOfDay> onTimeSelected;

  const TimeSlotPicker({
    super.key,
    required this.availableTimeSlots,
    required this.selectedTime,
    required this.isLoading,
    this.isScheduleNotSet = false,
    required this.onTimeSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
            context.tr('choose_time'),
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimaryOf(context),
            ),
          ),
          SizedBox(height: 8),
          Text(
            context.tr('choose_time_subtitle'),
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textLightOf(context),
            ),
          ),
          SizedBox(height: 20),

          // Loading state
          if (isLoading)
            Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )
          // Schedule not set state
          else if (isScheduleNotSet)
            Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 60,
                      color: Colors.orange[300],
                    ),
                    SizedBox(height: 16),
                    Text(
                      context.tr('doctor_schedule_not_set'),
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.textPrimaryOf(context),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      context.tr('try_again_later_or_other_doctor'),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textLightOf(context),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          // Empty state for current day
          else if (availableTimeSlots.isEmpty)
            Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: Column(
                  children: [
                    Icon(
                      Icons.event_busy,
                      size: 60,
                      color: Colors.grey[400],
                    ),
                    SizedBox(height: 16),
                    Text(
                      context.tr('no_slots_available'),
                      style: AppTextStyles.labelLarge.copyWith(
                        color: AppColors.textLightOf(context),
                        fontWeight: FontWeight.w500,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      context.tr('pick_another_day'),
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textLightOf(context),
                      ),
                    ),
                  ],
                ),
              ),
            )
          // Available time slots
          else
            GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 2.5,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: availableTimeSlots.length,
              itemBuilder: (context, index) {
                final time = availableTimeSlots[index];
                final isSelected = selectedTime?.hour == time.hour && 
                                   selectedTime?.minute == time.minute;
                final period = time.hour < 12 ? context.tr('am') : context.tr('pm');
                final hour = time.hour > 12 ? time.hour - 12 : (time.hour == 0 ? 12 : time.hour);
                final timeString = '${hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

                return InkWell(
                  onTap: () {
                    onTimeSelected(time);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.backgroundOf(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.borderOf(context),
                        width: 1.5,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$timeString $period',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: isSelected ? AppColors.surface : AppColors.textPrimaryOf(context),
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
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
