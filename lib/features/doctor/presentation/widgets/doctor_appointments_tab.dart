import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import '../../../../../widgets/custom_app_bar.dart';
import 'doctor_appointment_card.dart';

class DoctorAppointmentsTab extends StatefulWidget {
  const DoctorAppointmentsTab({super.key});

  @override
  State<DoctorAppointmentsTab> createState() => _DoctorAppointmentsTabState();
}

class _DoctorAppointmentsTabState extends State<DoctorAppointmentsTab> {
  bool _showPending = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocListener<AppointmentCubit, AppointmentState>(
        listener: (context, state) {
          if (state.successMessage != null) {
            _showSnackBar(context, state.successMessage!, AppColors.success);
            context.read<AppointmentCubit>().clearMessages();
          }
          if (state.errorMessage != null) {
            _showSnackBar(context, state.errorMessage!, AppColors.error);
            context.read<AppointmentCubit>().clearMessages();
          }
        },
        child: BlocBuilder<AppointmentCubit, AppointmentState>(
          builder: (context, state) {
            final pendingAppointments = state.appointments.where((a) => a.isPending).toList();
            final acceptedAppointments = state.appointments.where((a) => a.isConfirmed).toList();
            
            final displayedAppointments = _showPending 
                ? pendingAppointments 
                : acceptedAppointments;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildSliverAppBar(context),
                SliverToBoxAdapter(
                  child: _buildToggleSwitch(pendingAppointments.length, acceptedAppointments.length),
                ),
                if (displayedAppointments.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return DoctorAppointmentCard(
                            appointment: displayedAppointments[index],
                            isPending: _showPending,
                          );
                        },
                        childCount: displayedAppointments.length,
                      ),
                    ),
                  ),
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(40),
            bottomRight: Radius.circular(40),
          ),
        ),
        child: Row(
          children: [
            Text(
              context.tr('appointments'),
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.surface,
                fontWeight: FontWeight.w900,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () async {
                final uid = context.read<AuthCubit>().state.currentUser?.uid;
                if (uid != null) {
                  await context.read<AppointmentCubit>().loadAppointmentsPaged(
                        uid: uid,
                        isPatient: false,
                      );
                }
              },
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.surface.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Iconsax.refresh, color: AppColors.surface, size: 20),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleSwitch(int pendingCount, int acceptedCount) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppColors.softShadow,
      ),
      child: Row(
        children: [
          _buildToggleItem(
            label: context.tr("pending"),
            count: pendingCount,
            isSelected: _showPending,
            onTap: () => setState(() => _showPending = true),
          ),
          _buildToggleItem(
            label: context.tr("accepted"),
            count: acceptedCount,
            isSelected: !_showPending,
            onTap: () => setState(() => _showPending = false),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
            boxShadow: isSelected ? [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, 4),
              )
            ] : [],
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: isSelected ? AppColors.surface : AppColors.textSecondary,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (count > 0) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.surface.withValues(alpha: 0.2) : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    count.toString(),
                    style: AppTextStyles.labelSmall.copyWith(
                      color: isSelected ? AppColors.surface : AppColors.primary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.surface,
              shape: BoxShape.circle,
              boxShadow: AppColors.softShadow,
            ),
            child: Icon(
              _showPending ? Iconsax.calendar_remove : Iconsax.calendar_tick,
              size: 64,
              color: AppColors.primary.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _showPending ? context.tr('no_pending_requests') : context.tr('no_accepted_appointments'),
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            context.tr('pull_to_refresh'),
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: AppTextStyles.labelLarge.copyWith(color: AppColors.surface, fontWeight: FontWeight.bold),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(24),
      ),
    );
  }
}
