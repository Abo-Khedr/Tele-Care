import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/navigation/routes.dart';
import '../../../../../core/localization/app_localizations.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/chat/presentation/screens/chat_detail_screen.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;

  const AppointmentCard({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    final statusColor = _getStatusColor(appointment.status);
    final locale = Localizations.localeOf(context).languageCode;
    final dateStr = DateFormat('d MMM yyyy', locale).format(appointment.dateTime);
    final timeStr = DateFormat('h:mm a', locale).format(appointment.dateTime);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                _buildDoctorAvatar(appointment.doctorUid),
                const SizedBox(width: 12),
                Expanded(child: _buildDoctorInfo(context)),
                _buildStatusChip(context, statusColor),
              ],
            ),
          ),
          _buildCompactDetails(context, dateStr, timeStr),
          _buildActionButtons(context),
        ],
      ),
    );
  }

  Widget _buildDoctorAvatar(String doctorUid) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        Doctor? doctor;
        try {
          doctor = state.allDoctors.firstWhere((d) => d.id == doctorUid);
        } catch (_) {}

        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: AppColors.primary.withValues(alpha: 0.05),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: doctor?.imageUrl != null && doctor!.imageUrl.isNotEmpty
                ? CachedNetworkImage(
                    imageUrl: doctor.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    errorWidget: (context, url, error) => const Icon(Iconsax.user, color: AppColors.primary, size: 18),
                  )
                : const Icon(Iconsax.user, color: AppColors.primary, size: 22),
          ),
        );
      },
    );
  }

  Widget _buildDoctorInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (appointment.doctorName ?? "").isNotEmpty ? appointment.doctorName! : context.tr('loading'),
          style: AppTextStyles.labelLarge.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          context.trSpecialty(appointment.doctorSpecialization),
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textLight,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        context.tr('status_${appointment.status}'),
        style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 9),
      ),
    );
  }

  Widget _buildCompactDetails(BuildContext context, String date, String time) {
    final isVideo = appointment.type == 'video' || appointment.type == 'video_call' || appointment.type == 'video_consultation';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFF),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Iconsax.calendar_1, size: 12, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(date, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          Row(
            children: [
              const Icon(Iconsax.clock, size: 12, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(time, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            ],
          ),
          Icon(
            isVideo ? Iconsax.video5 : Iconsax.home_25, 
            size: 14, 
            color: isVideo ? AppColors.secondary : Colors.orange,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final canChat = appointment.status == 'confirmed' || appointment.status == 'upcoming' || appointment.status == 'accepted';
    
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 36,
              child: ElevatedButton(
                onPressed: () => Navigator.pushNamed(context, AppRoutes.appointmentDetail, arguments: appointment),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: EdgeInsets.zero,
                ),
                child: Text(context.tr('details'), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ),
          ),
          if (canChat) ...[
            const SizedBox(width: 8),
            _buildSmallIconBtn(
              context, 
              icon: Iconsax.message_text5, 
              color: AppColors.secondary,
              onTap: () async {
                final chatCubit = context.read<ChatCubit>();
                final chatId = await chatCubit.startChat(
                  currentUserId: appointment.patientUid,
                  otherUserId: appointment.doctorUid,
                  patientId: appointment.patientUid,
                  doctorId: appointment.doctorUid,
                  patientName: appointment.patientName,
                  doctorName: appointment.doctorName ?? '',
                );

                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatDetailScreen(
                        chatId: chatId,
                        otherName: appointment.doctorName ?? '',
                        otherId: appointment.doctorUid,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSmallIconBtn(BuildContext context, {required IconData icon, required Color color, required VoidCallback onTap}) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
      case 'accepted':
      case 'upcoming': return AppColors.primary;
      case 'pending': return AppColors.warning;
      case 'completed': return AppColors.success;
      case 'cancelled':
      case 'rejected': return AppColors.error;
      default: return AppColors.textLight;
    }
  }
}
