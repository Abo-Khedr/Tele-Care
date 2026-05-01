import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import 'appointment_card.dart';

class AppointmentsTab extends StatefulWidget {
  const AppointmentsTab({super.key});

  @override
  State<AppointmentsTab> createState() => _AppointmentsTabState();
}

class _AppointmentsTabState extends State<AppointmentsTab> {
  int _selectedTabIndex = 0; // 0 for Upcoming, 1 for Past

  @override
  void initState() {
    super.initState();
    _loadAppointments(true);
  }

  void _loadAppointments(bool isUpcoming) {
    final authCubit = context.read<AuthCubit>();
    if (authCubit.state.currentFirebaseUser != null) {
      context.read<AppointmentCubit>().loadAppointmentsPaged(
            uid: authCubit.state.currentFirebaseUser!.uid,
            isPatient: true,
            isUpcoming: isUpcoming,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: Stack(
        children: [
          Positioned(
            top: 0, left: 0, right: 0, height: 180,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.08),
                    const Color(0xFFF8FAFF),
                  ],
                ),
              ),
            ),
          ),
          
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context),
                _buildTabs(context),
                Expanded(
                  child: BlocBuilder<AppointmentCubit, AppointmentState>(
                    builder: (context, state) {
                      final appointments = state.appointments;

                      if (state.isLoading && appointments.isEmpty) {
                        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                      }

                      if (appointments.isEmpty) {
                        return _buildEmptyState(context);
                      }

                      return RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () async => _loadAppointments(_selectedTabIndex == 0),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                          itemCount: appointments.length + (state.isLoadingMore ? 1 : 0),
                          physics: const BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            if (index == appointments.length) {
                              return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2)));
                            }
                            return AppointmentCard(appointment: appointments[index]);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('my_appointments'),
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _selectedTabIndex == 0 
                  ? context.tr('upcoming_appointments_subtitle') 
                  : context.tr('past_appointments_subtitle'),
                style: AppTextStyles.bodySmall.copyWith(color: AppColors.textLight, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          _buildSmallRefreshBtn(),
        ],
      ),
    );
  }

  Widget _buildSmallRefreshBtn() {
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: IconButton(
        icon: const Icon(Iconsax.refresh, size: 18, color: AppColors.primary),
        onPressed: () => _loadAppointments(_selectedTabIndex == 0),
        padding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          _buildTab(context, index: 0, label: 'upcoming_tab', icon: Iconsax.calendar_tick),
          _buildTab(context, index: 1, label: 'past_tab', icon: Iconsax.calendar_edit),
        ],
      ),
    );
  }

  Widget _buildTab(BuildContext context, {required int index, required String label, required IconData icon}) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          if (_selectedTabIndex != index) {
            setState(() => _selectedTabIndex = index);
            _loadAppointments(index == 0);
          }
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: isSelected ? Colors.white : AppColors.textLight),
              const SizedBox(width: 8),
              Text(
                context.tr(label),
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textLight,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final isUpcoming = _selectedTabIndex == 0;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isUpcoming ? Iconsax.calendar_tick : Iconsax.calendar_remove,
            size: 64,
            color: AppColors.primary.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 16),
          Text(
            context.tr(isUpcoming ? 'no_upcoming_appointments' : 'no_past_appointments'),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            context.tr('start_booking_msg'),
            style: const TextStyle(fontSize: 13, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }
}
