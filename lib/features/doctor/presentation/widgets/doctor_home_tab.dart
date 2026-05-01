import 'package:easy_localization/easy_localization.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/appointment/presentation/screens/video_call_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/features/doctor/presentation/widgets/followup_booking_sheet.dart';
import 'package:tele_care/core/navigation/routes.dart';

class DoctorHomeTab extends StatefulWidget {
  final VoidCallback onViewAllTap;

  const DoctorHomeTab({super.key, required this.onViewAllTap});

  @override
  State<DoctorHomeTab> createState() => _DoctorHomeTabState();
}

class _DoctorHomeTabState extends State<DoctorHomeTab> {
  @override
  void initState() {
    super.initState();
    _subscribeToAppointments();
  }

  void _subscribeToAppointments() {
    final authState = context.read<AuthCubit>().state;
    final uid = authState.currentUser?.uid ?? authState.currentFirebaseUser?.uid;
    if (uid != null) {
      context.read<AppointmentCubit>().subscribeToAppointments(uid, false);
      context.read<AppointmentCubit>().getAppointmentCounts(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        final authState = context.read<AuthCubit>().state;
        final uid = authState.currentUser?.uid ?? authState.currentFirebaseUser?.uid;
        if (uid != null) {
          await Future.wait([
            context.read<AppointmentCubit>().getAppointmentCounts(uid),
          ]);
        }
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader(context)),
          SliverPadding(
            padding: const EdgeInsets.all(24),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // 1. Quick Stats Row
                BlocBuilder<AppointmentCubit, AppointmentState>(
                  builder: (context, state) {
                    return Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            context,
                            context.tr('todays_appointments'),
                            state.todayCount.toString(),
                            Iconsax.calendar_tick,
                            AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            context.tr('pending_requests'),
                            state.pendingCount.toString(),
                            Iconsax.timer_1,
                            Colors.orange,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            context,
                            context.tr('completed_today'),
                            state.confirmedCount.toString(),
                            Iconsax.verify,
                            AppColors.success,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 32),

                // 2. Up Next Section
                _buildSectionHeader(
                  context,
                  title: context.tr('appointment_details'),
                  onTap: widget.onViewAllTap,
                  actionLabel: context.tr('view_all'),
                ),
                const SizedBox(height: 16),
                BlocBuilder<AppointmentCubit, AppointmentState>(
                  builder: (context, state) {
                    if (state.isLoading && state.appointments.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    return _buildNextAppointmentCard(context, state.appointments);
                  },
                ),

                const SizedBox(height: 32),

                // 3. Weekly Stats Section
                _buildSectionHeader(context, title: context.tr('weekly_activity')),
                const SizedBox(height: 16),
                BlocBuilder<AppointmentCubit, AppointmentState>(
                  builder: (context, state) {
                    return _buildWeeklyChart(context, state.appointments);
                  },
                ),

                const SizedBox(height: 100), // Spacing for bottom nav
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, {required String title, VoidCallback? onTap, String? actionLabel}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.titleLarge.copyWith(
            fontWeight: FontWeight.w900,
            color: AppColors.textPrimary,
          ),
        ),
        if (onTap != null)
          TextButton(
            onPressed: onTap,
            child: Text(
              actionLabel ?? '',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 40),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: BlocBuilder<DoctorCubit, DoctorState>(
        builder: (context, state) {
          final doctor = state.mainDoctor;
          return Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.surface.withValues(alpha: 0.3),
                    width: 3,
                  ),
                ),
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.surface.withValues(alpha: 0.2),
                  backgroundImage: doctor != null && doctor.imageUrl.isNotEmpty
                      ? NetworkImage(doctor.imageUrl)
                      : null,
                  child: doctor != null && doctor.imageUrl.isEmpty
                      ? Text(
                          _getInitials(doctor.name),
                          style: AppTextStyles.headlineSmall.copyWith(
                            color: AppColors.surface,
                            fontWeight: FontWeight.w900,
                          ),
                        )
                      : doctor == null
                          ? const Icon(Iconsax.user, color: AppColors.surface)
                          : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(state.greetingMessage),
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.surface.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${context.tr('doctor_prefix')} ${doctor?.name ?? "..."}',
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: AppColors.surface,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return "D";
    List<String> parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.labelSmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildNextAppointmentCard(
    BuildContext context,
    List<Appointment> appointments,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayAppointments = appointments.where((a) {
      final appDate = DateTime(
        a.dateTime.year,
        a.dateTime.month,
        a.dateTime.day,
      );
      final isConfirmed = a.status == 'confirmed' || a.status == 'accepted';
      final isSameDay =
          appDate.year == today.year &&
          appDate.month == today.month &&
          appDate.day == today.day;
      final isAfterNow = a.dateTime.isAfter(
        now.subtract(const Duration(minutes: 30)),
      );

      return isConfirmed && isSameDay && isAfterNow;
    }).toList();

    if (todayAppointments.isNotEmpty) {
      todayAppointments.sort((a, b) => a.dateTime.compareTo(b.dateTime));
      return _buildAppointmentCard(
        context,
        todayAppointments.first,
        isToday: true,
      );
    }

    final upcomingList = appointments
        .where((a) => (a.status == 'confirmed' || a.status == 'accepted') && a.dateTime.isAfter(now))
        .toList();

    upcomingList.sort((a, b) => a.dateTime.compareTo(b.dateTime));

    if (upcomingList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.softShadow,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Iconsax.calendar_remove,
                size: 32,
                color: AppColors.primary.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              context.tr('no_upcoming_appointments'),
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    return _buildAppointmentCard(context, upcomingList.first, isToday: false);
  }

  Widget _buildAppointmentCard(
    BuildContext context,
    Appointment appointment, {
    required bool isToday,
  }) {
    final themeColor = isToday ? AppColors.primary : const Color(0xFF6C63FF);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: themeColor.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: themeColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Iconsax.user, color: themeColor, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.patientName.isNotEmpty ? appointment.patientName : context.tr('patient'),
                        style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(appointment.type.toLowerCase()),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: themeColor.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.clock, color: themeColor, size: 14),
                      const SizedBox(width: 4),
                      Text(
                        DateFormat('hh:mm a').format(appointment.dateTime),
                        style: AppTextStyles.labelSmall.copyWith(
                          color: themeColor,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: isToday ? () => _showEndVisitDialog(context, appointment) : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: AppColors.surface,
                      disabledBackgroundColor: AppColors.border,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      isToday ? context.tr('complete_visit') : context.tr('upcoming'),
                      style: AppTextStyles.buttonLarge.copyWith(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                if (isToday && appointment.type.toLowerCase().contains('video')) ...[
                  const SizedBox(width: 12),
                  InkWell(
                    onTap: () {
                      if (appointment.videoCallUrl != null) {
                        context.read<AppointmentCubit>().toggleCallStatus(appointment.id, true);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoCallScreen(
                              callUrl: appointment.videoCallUrl!,
                              doctorName: appointment.patientName,
                              appointmentId: appointment.id,
                              isDoctor: true,
                            ),
                          ),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Iconsax.video5, color: AppColors.primary, size: 24),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyChart(
    BuildContext context,
    List<Appointment> appointments,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    List<int> counts = [];
    List<String> dayNames = [];

    for (int i = 6; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final completedCount = appointments.where((a) {
        final appDate = DateTime(a.dateTime.year, a.dateTime.month, a.dateTime.day);
        return appDate.year == day.year &&
            appDate.month == day.month &&
            appDate.day == day.day &&
            (a.status == 'completed' || a.status == 'confirmed' || a.status == 'accepted');
      }).length;

      counts.add(completedCount);
      dayNames.add(_getDayNameAbbreviation(day.weekday));
    }

    final maxCount = counts.isEmpty ? 1 : counts.reduce((a, b) => a > b ? a : b);
    final maxHeight = maxCount == 0 ? 1 : maxCount;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        boxShadow: AppColors.softShadow,
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                context.tr('patient_activity'),
                style: AppTextStyles.labelLarge.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                context.tr('last_7_days'),
                style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(7, (index) {
              final count = counts[index];
              final isToday = index == 6;
              final height = maxHeight > 0 ? (count / maxHeight * 80) : 0.0;

              return Expanded(
                child: Column(
                  children: [
                    Text(
                      count > 0 ? count.toString() : '',
                      style: AppTextStyles.labelSmall.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isToday ? AppColors.primary : AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: height < 4 ? 4 : height,
                      width: 14,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isToday
                              ? [AppColors.primary, AppColors.primary.withValues(alpha: 0.6)]
                              : [AppColors.border, AppColors.border.withValues(alpha: 0.5)],
                        ),
                        borderRadius: BorderRadius.circular(7),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      dayNames[index],
                      style: AppTextStyles.labelSmall.copyWith(
                        color: isToday ? AppColors.primary : AppColors.textSecondary,
                        fontWeight: isToday ? FontWeight.w900 : FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  String _getDayNameAbbreviation(int weekday) {
    switch (weekday) {
      case 1: return 'mon_short'.tr();
      case 2: return 'tue_short'.tr();
      case 3: return 'wed_short'.tr();
      case 4: return 'thu_short'.tr();
      case 5: return 'fri_short'.tr();
      case 6: return 'sat_short'.tr();
      case 7: return 'sun_short'.tr();
      default: return '';
    }
  }

  void _showEndVisitDialog(BuildContext context, Appointment appointment) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        title: Text(context.tr('end_visit'), style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w900)),
        content: Text(
          context.tr('book_followup_question', args: [appointment.patientName]),
          style: AppTextStyles.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              context.read<AppointmentCubit>().completeAppointment(appointment.id);
              Navigator.pop(ctx);
            },
            child: Text(context.tr('no_end_only'), style: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _showSmartBookingSheet(context, appointment);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            child: Text(context.tr('yes_book_followup'), style: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showSmartBookingSheet(BuildContext context, Appointment oldApp) {
    final doctor = context.read<DoctorCubit>().state.mainDoctor;
    if (doctor == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FollowUpBookingSheet(
        patientUid: oldApp.patientUid,
        patientName: oldApp.patientName,
        doctor: doctor,
        onBook: (dateTime) {
          context.read<AppointmentCubit>().createAppointment(
            doctorId: doctor.id,
            dateTime: dateTime,
            doctorName: doctor.name,
            doctorSpecialization: doctor.specialization,
            patientName: oldApp.patientName,
            patientUid: oldApp.patientUid,
            notes: 'Follow-up appointment',
          );
          // Show success snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(context.tr('appointment_booked_success')),
              backgroundColor: AppColors.success,
            ),
          );
        },
      ),
    );
  }
}
