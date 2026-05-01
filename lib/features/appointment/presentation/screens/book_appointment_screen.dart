import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import '../widgets/appointment_calendar.dart';
import '../widgets/appointment_type_selector.dart';
import '../widgets/appointment_success.dart';
import '../widgets/time_slot_picker.dart';
import '../widgets/appointment_review.dart';

class BookAppointmentScreen extends StatefulWidget {
  final Doctor doctor;
  
  const BookAppointmentScreen({super.key, required this.doctor});

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  int _currentStep = 1;
  final int _totalSteps = 3;
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay? _selectedTime;
  String _selectedType = 'video';
  final TextEditingController _notesController = TextEditingController();
  bool _isBooking = false;
  bool _isSuccess = false;

  DateTime _focusedMonth = DateTime.now();
  List<TimeOfDay> _availableTimeSlots = [];
  bool _isLoadingTimeSlots = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAvailableTimeSlots();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_currentStep < _totalSteps) {
      setState(() {
        _currentStep++;
      });
    } else {
      _confirmBooking();
    }
  }

  void _prevStep() {
    if (_currentStep > 1) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _loadAvailableTimeSlots() async {
    setState(() {
      _isLoadingTimeSlots = true;
    });

    try {
      final appointmentCubit = context.read<AppointmentCubit>();
      
      final availableSlots = await appointmentCubit.getAvailableTimeSlots(
        widget.doctor,
        _selectedDate,
      );

      setState(() {
        _availableTimeSlots = availableSlots;
        _isLoadingTimeSlots = false;
        
        if (_selectedTime != null && !_availableTimeSlots.contains(_selectedTime)) {
          _selectedTime = null;
        }
      });
    } catch (e) {
      debugPrint('Error loading available time slots: $e');
      setState(() {
        _availableTimeSlots = [];
        _isLoadingTimeSlots = false;
      });
    }
  }

  Future<void> _confirmBooking() async {
    if (_selectedTime == null) return;

    setState(() {
      _isBooking = true;
    });

    try {
      final authCubit = context.read<AuthCubit>();
      final appointmentCubit = context.read<AppointmentCubit>();

      final doctor = widget.doctor;
      final patient = authCubit.state.currentUser;

      if (patient != null) {
        final appointmentDateTime = DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        final success = await appointmentCubit.createAppointment(
          patientUid: patient.uid,
          doctorId: doctor.id,
          dateTime: appointmentDateTime,
          notes: _notesController.text,
          doctorName: doctor.name,
          doctorSpecialization: doctor.specialization,
          type: _selectedType,
          patientName: patient.name,
          videoCallUrl: _selectedType == 'video' 
              ? 'https://meet.ffmuc.net/telecare-${doctor.id}-${DateTime.now().millisecondsSinceEpoch}#config.prejoinPageEnabled=false' 
              : null,
        );

        if (mounted) {
          if (success) {
            // Reload appointments for the patient
            await appointmentCubit.loadAppointmentsPaged(
              uid: patient.uid,
              isPatient: true,
              isUpcoming: true,
            );
            
            setState(() {
              _isSuccess = true;
              _isBooking = false;
            });
          } else {
            setState(() {
              _isBooking = false;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.tr('booking_failed'))),
            );
          }
        }
      } else {
        setState(() {
          _isBooking = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('please_login_first'))),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isBooking = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${context.tr("booking_error")}: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isSuccess) {
      return AppointmentSuccess(
        selectedDate: _selectedDate,
        selectedTime: _selectedTime,
        selectedType: _selectedType,
        doctorName: widget.doctor.name,
        onGoToAppointments: () {
          Navigator.pop(context); // Close success screen
          // Navigate to appointments tab (handled by parent or route)
        },
        onGoHome: () {
          Navigator.pop(context);
        },
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(160),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            colors: [AppColors.primary, AppColors.primary.withValues(alpha: 0.8)],
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(20),
              bottomRight: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios_new, color: AppColors.surface),
                        onPressed: _prevStep,
                        padding: EdgeInsets.zero,
                        constraints: BoxConstraints(),
                      ),
                    ],
                  ),
                ),
                Text(
                  context.tr('book_appointment'),
                  style: AppTextStyles.titleLarge.copyWith(
                    color: AppColors.surface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr('step_counter', args: [_currentStep.toString(), _totalSteps.toString()]),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.surface.withValues(alpha: 0.9),
                  ),
                ),
                SizedBox(height: 8),
                _buildProgressIndicator(),
                SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: _buildCurrentStep(),
              ),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: _currentStep / _totalSteps,
          backgroundColor: AppColors.surface.withValues(alpha: 0.3),
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.surface),
          minHeight: 6,
        ),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 1:
        return AppointmentCalendar(
          focusedMonth: _focusedMonth,
          selectedDate: _selectedDate,
          onDateSelected: (date) {
            setState(() {
              _selectedDate = date;
              _selectedTime = null;
            });
            _loadAvailableTimeSlots();
          },
          onMonthChanged: (date) {
            setState(() {
              _focusedMonth = date;
            });
          },
        );
      case 2:
        return TimeSlotPicker(
          availableTimeSlots: _availableTimeSlots,
          selectedTime: _selectedTime,
          isLoading: _isLoadingTimeSlots,
          isScheduleNotSet: widget.doctor.workingDays.isEmpty,
          onTimeSelected: (time) {
            setState(() {
              _selectedTime = time;
            });
          },
        );
      case 3:
        return AppointmentReview(
          selectedDate: _selectedDate,
          selectedTime: _selectedTime,
          selectedType: _selectedType, // this is always 'video'
          notesController: _notesController,
        );
      default:
        return Container();
    }
  }

  Widget _buildBottomBar() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: _isBooking ? null : _nextStep,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _isBooking
              ? CircularProgressIndicator(color: AppColors.surface)
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentStep == _totalSteps ? context.tr('confirm_booking') : context.tr('next'),
                      style: AppTextStyles.buttonText.copyWith(color: AppColors.surface),
                    ),
                    if (_currentStep != _totalSteps) ...[
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward_ios, color: AppColors.surface),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
