import 'package:easy_localization/easy_localization.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/chat/presentation/screens/chat_list_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/doctor/presentation/widgets/doctor_home_tab.dart';
import '../widgets/doctor_appointments_tab.dart';
import '../widgets/doctor_profile_tab.dart';
import 'doctor_settings_screen.dart';
import '../../../../../core/theme/app_colors.dart';

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key});

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadAppointments();
  }

  void _loadAppointments() {
    Future.delayed(Duration.zero, () {
      if (mounted) {
        final authState = context.read<AuthCubit>().state;
        final uid = authState.currentUser?.uid ?? authState.currentFirebaseUser?.uid;
        
        if (uid != null) {
          context.read<AppointmentCubit>().loadAppointmentsPaged(
                uid: uid,
                isPatient: false,
              );
          context.read<AppointmentCubit>().getAppointmentCounts(uid);
          context.read<DoctorCubit>().loadDoctorForDashboard(uid);
        }
      }
    });
  }

  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _switchToAppointmentsTab() {
    _onTabSelected(1);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundOf(context),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DoctorHomeTab(onViewAllTap: _switchToAppointmentsTab),
          const DoctorAppointmentsTab(),
          const ChatListScreen(),
          const DoctorProfileTab(), // We will upgrade DoctorProfileTab to include settings
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      padding: const EdgeInsets.only(bottom: 24, left: 20, right: 20),
      color: Colors.transparent,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    overflow: TextOverflow.ellipsis,
                  );
                }
                return const TextStyle(fontSize: 11);
              }),
            ),
            child: NavigationBar(
              height: 70,
              backgroundColor: AppColors.surface,
              elevation: 0,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onTabSelected,
              indicatorColor: AppColors.primary.withValues(alpha: 0.1),
              labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
              destinations: [
                _buildNavDestination(
                  icon: Iconsax.grid_1,
                  selectedIcon: Iconsax.grid_5,
                  label: context.tr('home'),
                ),
                _buildNavDestination(
                  icon: Iconsax.calendar_1,
                  selectedIcon: Iconsax.calendar_2,
                  label: context.tr('appointments'),
                ),
                _buildNavDestination(
                  icon: Iconsax.messages_1,
                  selectedIcon: Iconsax.messages_2,
                  label: context.tr('chat'),
                ),
                _buildNavDestination(
                  icon: Iconsax.user,
                  selectedIcon: Iconsax.user_octagon,
                  label: context.tr('profile'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  NavigationDestination _buildNavDestination({
    required IconData icon,
    required IconData selectedIcon,
    required String label,
  }) {
    return NavigationDestination(
      icon: Icon(icon, color: AppColors.textLight),
      selectedIcon: Icon(selectedIcon, color: AppColors.primary),
      label: label,
    );
  }
}

