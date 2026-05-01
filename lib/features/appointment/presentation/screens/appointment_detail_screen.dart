import 'package:easy_localization/easy_localization.dart';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/localization/app_localizations.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:tele_care/widgets/custom_app_bar.dart';

class AppointmentDetailScreen extends StatelessWidget {
  final Appointment appointment;

  const AppointmentDetailScreen({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final dateStr = DateFormat('EEEE, d MMMM yyyy', locale).format(appointment.dateTime);
    final timeStr = DateFormat('h:mm a', locale).format(appointment.dateTime);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        title: context.tr('appointment_details'),
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildStatusHeader(context),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDoctorSection(context),
                  const SizedBox(height: 32),
                  _buildDateTimeSection(context, dateStr, timeStr),
                  const SizedBox(height: 32),
                  _buildTypeSection(context),
                  if (appointment.notes?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 32),
                    _buildNotesSection(context),
                  ],
                  const SizedBox(height: 48),
                  _buildActionButtons(context),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(BuildContext context) {
    final statusColor = _getStatusColor(appointment.status);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(color: statusColor.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(_getStatusIcon(appointment.status), color: statusColor, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('status_${appointment.status}'),
                style: AppTextStyles.titleMedium.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getStatusMessage(context, appointment.status),
                style: AppTextStyles.bodySmall.copyWith(
                  color: statusColor.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'doctor'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
            boxShadow: AppColors.softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Iconsax.user, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appointment.doctorName ?? "...",
                      style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.trSpecialty(appointment.doctorSpecialization),

                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDateTimeSection(BuildContext context, String date, String time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'date_and_time'),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDetailCard(context, Iconsax.calendar_1, date, AppColors.primary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDetailCard(context, Iconsax.clock, time, Colors.orange),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeSection(BuildContext context) {
    final isVideo = appointment.type?.contains('video') ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'visit_type'),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: (isVideo ? Colors.blue : Colors.teal).withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: (isVideo ? Colors.blue : Colors.teal).withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Icon(
                isVideo ? Iconsax.video5 : Iconsax.message_text_1,
                color: isVideo ? Colors.blue : Colors.teal,
              ),
              const SizedBox(width: 12),
              Text(
                context.tr(isVideo ? 'video_consultation' : 'text_consultation'),
                style: AppTextStyles.labelLarge.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isVideo ? Colors.blue : Colors.teal,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(context, 'notes'),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
          ),
          child: Text(
            appointment.notes!,
            style: AppTextStyles.bodyMedium.copyWith(height: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final isConfirmed = appointment.status == 'confirmed' || appointment.status == 'accepted';
    final isCompleted = appointment.status == 'completed';
    final isVideo = appointment.type?.contains('video') ?? true;
    
    return Column(
      children: [
        if (isCompleted)
          _buildPrescriptionButton(context),
        if (isCompleted)
          const SizedBox(height: 16),
        if (isConfirmed && isVideo)
          _buildVideoCallButton(context),
        if (isConfirmed && isVideo)
          const SizedBox(height: 16),
        if (appointment.status == 'pending')
          _buildActionButton(
            context,
            'cancel_appointment',
            Iconsax.close_circle,
            AppColors.error,
            onTap: () {
              // TODO: Implement cancel
            },
            isOutline: true,
          ),
        const SizedBox(height: 16),
        _buildActionButton(
          context,
          'help_center',
          Iconsax.message_question,
          AppColors.primary,
          onTap: () {
             Navigator.pushNamed(context, '/support');
          },
          isOutline: true,
        ),
      ],
    );
  }

  Widget _buildVideoCallButton(BuildContext context) {
    final roomId = 'telecare_${appointment.id}';
    final callUrl = 'https://meet.ffmuc.net/$roomId#config.prejoinPageEnabled=false';

    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.videoCall, arguments: {
            'callUrl': callUrl,
            'doctorName': appointment.doctorName ?? '',
            'appointmentId': appointment.id,
          });
        },
        icon: const Icon(Icons.videocam_rounded, size: 24),
        label: Text(
          context.tr('start_video_call'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildPrescriptionButton(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF42A5F5)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1565C0).withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.viewPrescription, arguments: appointment.id);
        },
        icon: const Icon(Iconsax.document_text, size: 24),
        label: Text(
          context.tr('view_prescription'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String titleKey) {
    return Text(
      context.tr(titleKey),
      style: AppTextStyles.labelLarge.copyWith(
        color: AppColors.textLight,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildDetailCard(BuildContext context, IconData icon, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, 
    String labelKey, 
    IconData icon, 
    Color color, 
    {required VoidCallback onTap, bool isOutline = false}
  ) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: isOutline
        ? OutlinedButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 20),
            label: Text(context.tr(labelKey)),
            style: OutlinedButton.styleFrom(
              foregroundColor: color,
              side: BorderSide(color: color, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          )
        : ElevatedButton.icon(
            onPressed: onTap,
            icon: Icon(icon, size: 20),
            label: Text(context.tr(labelKey)),
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.orange;
      case 'confirmed': return Colors.blue;
      case 'accepted': return Colors.green;
      case 'completed': return Colors.teal;
      case 'cancelled':
      case 'rejected': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending': return Iconsax.timer_1;
      case 'confirmed': return Iconsax.tick_circle;
      case 'accepted': return Iconsax.verify;
      case 'completed': return Iconsax.award;
      case 'cancelled':
      case 'rejected': return Iconsax.close_circle;
      default: return Iconsax.info_circle;
    }
  }

  String _getStatusMessage(BuildContext context, String status) {
    switch (status) {
      case 'pending': return context.tr('status_pending_msg');
      case 'confirmed':
      case 'accepted': return context.tr('status_confirmed_msg');
      case 'completed': return context.tr('status_completed_msg');
      case 'cancelled': return context.tr('status_cancelled_msg');
      case 'rejected': return context.tr('status_rejected_msg');
      default: return "";
    }
  }
}
