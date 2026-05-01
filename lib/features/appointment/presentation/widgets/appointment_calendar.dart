import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/theme/app_colors.dart';

class AppointmentCalendar extends StatefulWidget {
  final DateTime focusedMonth;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final ValueChanged<DateTime> onMonthChanged;

  const AppointmentCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onMonthChanged,
  });

  @override
  State<AppointmentCalendar> createState() => _AppointmentCalendarState();
}

class _AppointmentCalendarState extends State<AppointmentCalendar> {
  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(widget.focusedMonth.year, widget.focusedMonth.month, 1);
    final firstWeekday = firstDayOfMonth.weekday % 7; // 0 for Sunday, etc.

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
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.calendar_today, color: AppColors.primary),
              ),
              SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('choose_date'),
                    style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    context.tr('choose_date_subtitle'),
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLightOf(context)),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 24),
          
          // Month Navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left),
                onPressed: () {
                  widget.onMonthChanged(DateTime(widget.focusedMonth.year, widget.focusedMonth.month - 1));
                },
              ),
              Text(
                DateFormat('MMMM yyyy', context.locale.languageCode).format(widget.focusedMonth),
                style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.bold),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right),
                onPressed: () {
                  widget.onMonthChanged(DateTime(widget.focusedMonth.year, widget.focusedMonth.month + 1));
                },
              ),
            ],
          ),
          SizedBox(height: 16),
          
          // Days Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              context.tr('sun_short'),
              context.tr('mon_short'),
              context.tr('tue_short'),
              context.tr('wed_short'),
              context.tr('thu_short'),
              context.tr('fri_short'),
              context.tr('sat_short')
            ]
                .map((day) => Text(day, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textLightOf(context), fontWeight: FontWeight.bold)))
                .toList(),
          ),
          SizedBox(height: 8),
          
          // Days Grid
          GridView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: 42, // 6 rows * 7 days
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final dayOffset = index - firstWeekday;
              final date = firstDayOfMonth.add(Duration(days: dayOffset));
              final isCurrentMonth = date.month == widget.focusedMonth.month;
              final isSelected = DateUtils.isSameDay(date, widget.selectedDate);
              final isToday = DateUtils.isSameDay(date, DateTime.now());
              final isPast = date.isBefore(DateTime.now().subtract(Duration(days: 1)));

              if (!isCurrentMonth) return SizedBox();

              return InkWell(
                onTap: isPast ? null : () {
                  widget.onDateSelected(date);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isPast 
                        ? Colors.grey[200]
                        : (isSelected ? AppColors.primary : (isToday ? AppColors.primary.withValues(alpha: 0.1) : null)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${date.day}',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: isPast
                          ? Colors.grey[400]
                          : (isSelected ? AppColors.surface : (isToday ? AppColors.primary : AppColors.textPrimaryOf(context))),
                      fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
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
