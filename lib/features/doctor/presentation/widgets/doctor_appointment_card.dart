import 'package:easy_localization/easy_localization.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/features/chat/presentation/screens/chat_detail_screen.dart';
import 'package:tele_care/features/appointment/presentation/screens/video_call_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/core/repositories/auth_repository.dart';
import '../../../../../widgets/user_avatar.dart';

class DoctorAppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final bool isPending;
  final bool isHistory;

  const DoctorAppointmentCard({
    super.key,
    required this.appointment,
    required this.isPending,
    this.isHistory = false,
  });

  Future<Map<String, dynamic>?> _fetchPatientData(BuildContext context) async {
    try {
      final authRepository = context.read<AuthRepository>();
      final user = await authRepository.getCurrentUser(appointment.patientUid);
      if (user != null) {
        return {
          'name': user.name,
          'imageUrl': user.imageUrl ?? '',
        };
      }
    } catch (e) {
      debugPrint('Error fetching patient data: $e');
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _fetchPatientData(context),
        builder: (context, snapshot) {
          final patientName = snapshot.data?['name'] ?? (snapshot.connectionState == ConnectionState.waiting ? '...' : context.tr('patient'));
          final patientImage = snapshot.data?['imageUrl'];
          
          return ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header: Avatar, Name, and Status Badge
                      Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withValues(alpha: 0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: UserAvatar(
                                name: patientName,
                                imageUrl: patientImage,
                                size: 56,
                                fontSize: 20,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  patientName,
                                  style: AppTextStyles.titleMedium.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF1A1C1E),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                _buildTypeBadge(context),
                              ],
                            ),
                          ),
                          _buildStatusBadge(context),
                        ],
                      ),
                      
                      const SizedBox(height: 20),
                      
                      // Info Row: Date and Time
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F9FA),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            _buildInfoItem(
                              context,
                              icon: Iconsax.calendar_1,
                              label: intl.DateFormat('d MMMM yyyy', context.locale.languageCode).format(appointment.dateTime),
                            ),
                            Container(
                              height: 24,
                              width: 1,
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              color: Colors.grey.withValues(alpha: 0.2),
                            ),
                            _buildInfoItem(
                              context,
                              icon: Iconsax.clock,
                              label: intl.DateFormat('h:mm a', context.locale.languageCode).format(appointment.dateTime),
                            ),
                          ],
                        ),
                      ),
                      
                      // Note section
                      if (appointment.notes.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Iconsax.note_21, size: 16, color: Color(0xFF636E72)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                appointment.notes,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: const Color(0xFF636E72),
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Action Buttons Area
                if (!isHistory) _buildActions(context, patientName),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, {required IconData icon, required String label}) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: const Color(0xFF2D3436),
                fontWeight: FontWeight.w600,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeBadge(BuildContext context) {
    final isVideo = appointment.type.contains('فيديو') || appointment.type.toLowerCase().contains('video');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: (isVideo ? AppColors.success : AppColors.primary).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isVideo ? Iconsax.video5 : Iconsax.message_text5,
            size: 14,
            color: isVideo ? AppColors.success : AppColors.primary,
          ),
          const SizedBox(width: 6),
          Text(
            appointment.type,
            style: AppTextStyles.labelSmall.copyWith(
              color: isVideo ? AppColors.success : AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(BuildContext context) {
    Color color;
    String text;
    
    if (appointment.isPending) {
      color = const Color(0xFFF39C12);
      text = context.tr('pending');
    } else if (appointment.isConfirmed) {
      color = AppColors.success;
      text = context.tr('accepted');
    } else {
      color = AppColors.error;
      text = context.tr('rejected');
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.2), width: 1),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildActions(BuildContext context, String patientName) {
    if (isPending) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Row(
          children: [
            Expanded(
              child: _buildActionButton(
                context,
                onPressed: () => context.read<AppointmentCubit>().confirmAppointment(appointment.id),
                icon: Iconsax.tick_circle,
                label: context.tr('accept'),
                color: AppColors.success,
                isPrimary: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildActionButton(
                context,
                onPressed: () => context.read<AppointmentCubit>().rejectAppointment(appointment.id),
                icon: Iconsax.close_circle,
                label: context.tr('reject'),
                color: AppColors.error,
                isPrimary: false,
              ),
            ),
          ],
        ),
      );
    }

    // For Confirmed Appointments
    final isVideo = appointment.type.contains('فيديو') || appointment.type.toLowerCase().contains('video');
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        children: [
          if (isVideo && appointment.videoCallUrl != null)
            _buildActionButton(
              context,
              onPressed: () {
                context.read<AppointmentCubit>().toggleCallStatus(appointment.id, true);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => VideoCallScreen(
                      callUrl: appointment.videoCallUrl!,
                      doctorName: patientName,
                      appointmentId: appointment.id,
                      isDoctor: true,
                    ),
                  ),
                );
              },
              icon: Iconsax.video5,
              label: context.tr('start_video_call'),
              color: AppColors.success,
              isPrimary: true,
              fullWidth: true,
            ),
          if (isVideo && appointment.videoCallUrl != null) const SizedBox(height: 12),
          _buildActionButton(
            context,
            onPressed: () => _handleChatNavigation(context, patientName),
            icon: Iconsax.message_text5,
            label: context.tr('chat_with_patient'),
            color: AppColors.primary,
            isPrimary: false,
            fullWidth: true,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required VoidCallback onPressed,
    required IconData icon,
    required String label,
    required Color color,
    required bool isPrimary,
    bool fullWidth = false,
  }) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: 48,
      child: isPrimary
          ? Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.8)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 20, color: AppColors.surface),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: AppTextStyles.labelMedium.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : OutlinedButton(
              onPressed: onPressed,
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: color.withValues(alpha: 0.5), width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: AppTextStyles.labelMedium.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _handleChatNavigation(BuildContext context, String patientName) async {
    try {
      final chatCubit = context.read<ChatCubit>();
      final doctorCubit = context.read<DoctorCubit>();
      final doctor = doctorCubit.state.mainDoctor;
      
      if (doctor != null) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
        
        final chatId = await chatCubit.startChat(
          currentUserId: doctor.id,
          otherUserId: appointment.patientUid,
          patientId: appointment.patientUid,
          doctorId: doctor.id,
          patientName: patientName,
          doctorName: doctor.name,
        );
        
        if (context.mounted) {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChatDetailScreen(
                chatId: chatId,
                otherName: patientName,
                otherId: appointment.patientUid,
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${context.tr("error_opening_chat")} $e')),
        );
      }
    }
  }
}

