import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import '../../../../../core/theme/app_colors.dart';

class FollowUpBookingSheet extends StatefulWidget {
  final Doctor doctor;
  final String patientUid;
  final String patientName;
  final Function(DateTime) onBook;

  const FollowUpBookingSheet({
    super.key,
    required this.doctor,
    required this.patientUid,
    required this.patientName,
    required this.onBook,
  });

  @override
  State<FollowUpBookingSheet> createState() => _FollowUpBookingSheetState();
}

class _FollowUpBookingSheetState extends State<FollowUpBookingSheet> {
  DateTime _selectedDate = DateTime.now().add(Duration(days: 7)); // Default +1 week
  TimeOfDay? _selectedTime;
  List<TimeOfDay> _availableSlots = [];
  bool _isLoadingSlots = false;

  @override
  void initState() {
    super.initState();
    _fetchSlots();
  }

  Future<void> _fetchSlots() async {
    setState(() {
      _isLoadingSlots = true;
      _selectedTime = null; // Reset time selection on date change
    });

    final slots = await context.read<AppointmentCubit>().getAvailableTimeSlots(widget.doctor, _selectedDate);

    if (mounted) {
      setState(() {
        _availableSlots = slots;
        _isLoadingSlots = false;
      });
    }
  }

  void _onDateSelected(DateTime date) {
    // Prevent picking past dates
    if (date.isBefore(DateTime.now().subtract(Duration(days: 1)))) return;
    
    setState(() {
      _selectedDate = date;
    });
    _fetchSlots();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.calendar_month, color: AppColors.primary),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('follow_up_appointment'),
                    style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${context.tr("for_patient")}: ${widget.patientName}',
                    style: AppTextStyles.labelSmall.copyWith(color: Colors.grey),
                  ),
                ],
              ),
              Spacer(),
              IconButton(
                icon: Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          
          SizedBox(height: 24),

          // Date Selection Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildSmartDateChip(context.tr('earliest_appointment'), Duration(days: 1)),
                SizedBox(width: 8),
                _buildSmartDateChip(context.tr('after_one_week'), Duration(days: 7)),
                SizedBox(width: 8),
                _buildSmartDateChip(context.tr('after_two_weeks'), Duration(days: 14)),
                SizedBox(width: 8),
                _buildSmartDateChip(context.tr('after_one_month'), Duration(days: 30)),
                SizedBox(width: 8),
                // Custom Date Picker
                ActionChip(
                  label: Row(
                    children: [
                      Icon(Icons.edit_calendar, size: 16, color: AppColors.primary),
                      SizedBox(width: 4),
                      Text(context.tr('other_date')),
                    ],
                  ),
                  backgroundColor: AppColors.surface,
                  side: BorderSide(color: AppColors.primary),
                  labelStyle: AppTextStyles.labelMedium.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(Duration(days: 365)),
                    );
                    if (picked != null) {
                      _onDateSelected(picked);
                    }
                  },
                ),
              ],
            ),
          ),
          
          SizedBox(height: 16),
          
          // Selected Date Display
          Container(
            padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Text(
                  context.tr('selected_date_colon'),
                  style: AppTextStyles.bodySmall.copyWith(color: Colors.grey[700]),
                ),
                Text(
                  DateFormat('EEEE, d MMMM yyyy', 'ar').format(_selectedDate),
                  style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ],
            ),
          ),

          SizedBox(height: 16),

          // Slots Grid
          Text(
            context.tr('available_slots_colon'),
            style: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          
          SizedBox(
            height: 200, // Fixed height for slots area
            child: _isLoadingSlots
                ? Center(child: CircularProgressIndicator())
                : _availableSlots.isEmpty
                    ? Center(
                        child: Text(
                          context.tr('no_available_slots_this_day'),
                          style: AppTextStyles.bodySmall.copyWith(color: Colors.grey),
                        ),
                      )
                    : GridView.builder(
                        itemCount: _availableSlots.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 2.2, // Rectangular chips
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) {
                          final slot = _availableSlots[index];
                          final isSelected = _selectedTime == slot;
                          
                          return InkWell(
                            onTap: () {
                              setState(() {
                                _selectedTime = slot;
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isSelected ? AppColors.primary : AppColors.surface,
                                border: Border.all(
                                  color: isSelected ? AppColors.primary : Colors.grey[300]!,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                slot.format(context),
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: isSelected ? AppColors.surface : AppColors.textPrimary,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),

          SizedBox(height: 24),

          // Confirm Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _selectedTime == null
                  ? null
                  : () {
                      final dateTime = DateTime(
                        _selectedDate.year,
                        _selectedDate.month,
                        _selectedDate.day,
                        _selectedTime!.hour,
                        _selectedTime!.minute,
                      );
                      widget.onBook(dateTime);
                      Navigator.pop(context); // Close sheet
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.grey[300],
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                context.tr('confirm_booking'),
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  DateTime _getNextWorkingDay(Duration minDelay) {
    var date = DateTime.now().add(minDelay);
    // Normalize time to start of day
    date = DateTime(date.year, date.month, date.day);
    
    // Safety Loop (Search next 60 days)
    for (int i = 0; i < 60; i++) {
      if (widget.doctor.workingDays.contains(date.weekday)) {
        return date;
      }
      date = date.add(Duration(days: 1));
    }
    return date; // Fallback
  }

  Widget _buildSmartDateChip(String label, Duration minDelay) {
    final date = _getNextWorkingDay(minDelay);
    
    // Format: "Thursday 15/10"
    final dayName = DateFormat('EEEE d/M', 'ar').format(date);
    
    final isSelected = date.year == _selectedDate.year && 
                       date.month == _selectedDate.month && 
                       date.day == _selectedDate.day;
                       
    return ChoiceChip(
      padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      label: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTextStyles.labelSmall.copyWith(fontSize: 10, color: isSelected ? AppColors.primary : Colors.grey[700])),
          Text(dayName, style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          )),
        ],
      ),
      selected: isSelected,
      onSelected: (_) => _onDateSelected(date),
      selectedColor: AppColors.primary.withValues(alpha: 0.1),
      showCheckmark: false,
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey[300]!),
      ),
    );
  }
}
