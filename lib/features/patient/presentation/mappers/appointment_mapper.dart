import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/localization/app_localizations.dart';
import 'package:tele_care/core/utils/number_utils.dart';
import '../models/appointment_view_data.dart';

class AppointmentMapper {
  static AppointmentViewData toViewData(
    BuildContext context, 
    Appointment appointment, 
    List<Doctor> allDoctors
  ) {
    final locale = Localizations.localeOf(context).languageCode;
    
    // Find doctor for image
    Doctor? doctor;
    try {
      doctor = allDoctors.firstWhere((d) => d.id == appointment.doctorUid);
    } catch (_) {}

    final now = DateTime.now();
    final isToday = appointment.dateTime.year == now.year &&
        appointment.dateTime.month == now.month &&
        appointment.dateTime.day == now.day;

    return AppointmentViewData(
      id: appointment.id,
      doctorId: appointment.doctorUid,
      doctorName: (appointment.doctorName ?? "").isNotEmpty ? appointment.doctorName! : "...",
      doctorSpecialization: context.trSpecialty(appointment.doctorSpecialization),
      doctorImageUrl: doctor?.imageUrl,
      status: appointment.status,
      statusText: _getStatusText(context, appointment.status),
      statusColor: _getStatusColor(context, appointment.status),
      formattedDate: DateFormat('d MMMM yyyy', locale).format(appointment.dateTime).trNumber(locale),
      formattedTime: DateFormat('h:mm a', locale).format(appointment.dateTime).trNumber(locale),
      typeLabel: context.tr(appointment.type.toLowerCase() == 'home' ? 'home_visit' : 'clinic_label'),
      isToday: isToday,
      canCancel: (appointment.status == 'pending' || appointment.status == 'confirmed') && 
                 appointment.dateTime.isAfter(DateTime.now()),
      canChat: appointment.status == 'confirmed' || appointment.status == 'upcoming' || appointment.status == 'accepted',
      canViewRecords: appointment.status == 'completed',
      verificationPin: null,
    );
  }

  static Color _getStatusColor(BuildContext context, String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return AppColors.primary;
      case 'upcoming': return AppColors.primary;
      case 'completed': return AppColors.success;
      case 'cancelled': return AppColors.error;
      default: return AppColors.textSecondaryOf(context);
    }
  }

  static String _getStatusText(BuildContext context, String status) {
    switch (status) {
      case 'pending': return context.tr('status_pending');
      case 'confirmed':
      case 'accepted':
      case 'upcoming': return context.tr('status_confirmed');
      case 'completed': return context.tr('status_completed');
      case 'cancelled': return context.tr('status_cancelled');
      case 'rejected': return context.tr('status_rejected');
      default: return status;
    }
  }
}

