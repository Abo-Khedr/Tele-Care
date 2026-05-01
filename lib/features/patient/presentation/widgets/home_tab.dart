import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:collection/collection.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:tele_care/core/utils/specialty_utils.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_state.dart';
import 'package:tele_care/features/appointment/data/models/appointment.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/appointment/presentation/screens/video_call_screen.dart';
import 'package:tele_care/features/patient/presentation/mappers/appointment_mapper.dart';
import 'patient_next_appointment_card.dart';
import 'doctor_list_card.dart';
import '../../../../../widgets/announcement_bar.dart';
import 'home/home_header.dart';
import 'home/home_search_bar.dart';
import 'home/home_promo_carousel.dart';
import 'home/home_specialties_list.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _subscribeToAppointments();
  }

  void _subscribeToAppointments() {
    final user = context.read<AuthCubit>().state.currentUser;
    if (user != null) {
      context.read<AppointmentCubit>().subscribeToAppointments(user.uid, true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showIncomingCallDialog(Appointment appointment) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: AppColors.surface,
        title: Row(
          children: [
            const Icon(Iconsax.video5, color: AppColors.success),
            const SizedBox(width: 12),
            Text(context.tr('incoming_call'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('doctor_calling_message', args: [appointment.doctorName ?? ''])),
            const SizedBox(height: 12),
            Text(
              appointment.doctorSpecialization ?? '',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Mark as inactive if they reject? Or just close dialog.
            },
            child: Text(context.tr('ignore'), style: TextStyle(color: AppColors.textLight)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => VideoCallScreen(
                    callUrl: appointment.videoCallUrl!,
                    doctorName: appointment.doctorName ?? 'Doctor',
                    appointmentId: appointment.id,
                    isDoctor: false,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.success,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(context.tr('join'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  List<Doctor> _filterDoctors(List<Doctor> doctors, String? selectedSpecialty) {
    List<Doctor> filtered = doctors;
    if (selectedSpecialty != null && selectedSpecialty.isNotEmpty) {
      filtered = filtered.where((doctor) => doctor.specialization == selectedSpecialty).toList();
    }
    if (_searchQuery.isEmpty) return filtered;

    final query = _searchQuery.toLowerCase();
    return filtered.where((doctor) {
      final nameMatch = doctor.name.toLowerCase().contains(query);
      final itemSpec = doctor.specialization.toLowerCase();
      final specMatch = itemSpec.contains(query);
      return nameMatch || specMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, doctorState) {
        final hasSelection = doctorState.selectedSpecialty != null && doctorState.selectedSpecialty!.isNotEmpty;
        final filteredDoctors = _filterDoctors(doctorState.allDoctors, doctorState.selectedSpecialty);

        return BlocListener<AppointmentCubit, AppointmentState>(
          listenWhen: (previous, current) {
            // Only trigger if an appointment just became active and wasn't before
            final activeNow = current.appointments.where((a) => a.isCallActive).toList();
            final activeBefore = previous.appointments.where((a) => a.isCallActive).map((a) => a.id).toSet();
            return activeNow.any((a) => !activeBefore.contains(a.id));
          },
          listener: (context, state) {
            final activeCall = state.appointments.firstWhereOrNull((a) => a.isCallActive);
            if (activeCall != null) {
              _showIncomingCallDialog(activeCall);
            }
          },
          child: RefreshIndicator(
          onRefresh: () async {
            await context.read<DoctorCubit>().refreshDoctors();
          },
          color: AppColors.primary,
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverAppBar(
                expandedHeight: 220,
                pinned: true,
                stretch: true,
                backgroundColor: AppColors.primary,
                elevation: 0,
                automaticallyImplyLeading: false,
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [StretchMode.zoomBackground],
                  background: const HomeHeader(),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(40),
                  child: Transform.translate(
                    offset: const Offset(0, 30),
                    child: HomeSearchBar(
                      controller: _searchController,
                      onChanged: (val) => setState(() => _searchQuery = val),
                      query: _searchQuery,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 45)), // Spacer for the overlapping search bar
              if (!hasSelection && _searchQuery.isEmpty) ...[
                const SliverToBoxAdapter(child: HomePromoCarousel()),
                const SliverToBoxAdapter(child: AnnouncementBar()),
                SliverToBoxAdapter(child: _buildNextAppointmentSection(context, doctorState.allDoctors)),
                const SliverToBoxAdapter(child: SizedBox(height: 8)),
                SliverToBoxAdapter(child: HomeSpecialtiesList(specialties: doctorState.specialties)),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          context.tr('top_doctors'),
                          style: AppTextStyles.headlineSmall.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.doctorList),
                          style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                          child: Text(
                            context.tr('see_all'),
                            style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 12)),
                _buildSliverDoctorsList(context, doctorState, filteredDoctors),
              ] else ...[
                SliverToBoxAdapter(child: _buildFilterHeader(context, doctorState)),
                _buildSliverDoctorsList(context, doctorState, filteredDoctors),
              ],
              const SliverToBoxAdapter(child: SizedBox(height: 120)),
            ],
          ),
        ),
      );
    },
  );
  }

  Widget _buildSliverDoctorsList(BuildContext context, DoctorState state, List<Doctor> filteredDoctors) {
    if (state.isLoading && state.allDoctors.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      );
    }
    
    if (filteredDoctors.isEmpty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Iconsax.search_status, size: 50, color: AppColors.textLight),
                const SizedBox(height: 16),
                Text(context.tr('no_results_found'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.textPrimary)),
              ],
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final doctor = filteredDoctors[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DoctorListCard(
                doctor: doctor,
                onTap: () => Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: doctor),
              ),
            );
          },
          childCount: filteredDoctors.length,
        ),
      ),
    );
  }

  Widget _buildNextAppointmentSection(BuildContext context, List<Doctor> allDoctors) {
    return BlocBuilder<AppointmentCubit, AppointmentState>(
      builder: (context, state) {
        if (state.isLoading || state.appointments.isEmpty) return const SizedBox.shrink();

        final upcomingAppointments = state.appointments
            .where((a) => a.status == 'confirmed' || a.status == 'accepted' || a.status == 'upcoming' || a.status == 'pending')
            .toList();
        
        if (upcomingAppointments.isEmpty) return const SizedBox.shrink();

        final nextApp = upcomingAppointments.first;
        final viewData = AppointmentMapper.toViewData(context, nextApp, allDoctors);

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr('next_appointment'),
                style: AppTextStyles.headlineSmall.copyWith(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              PatientNextAppointmentCard(viewData: viewData),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterHeader(BuildContext context, DoctorState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Row(
            children: [
              GestureDetector(
                onTap: () => context.read<DoctorCubit>().selectSpecialty(''),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.grey100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Iconsax.arrow_left, size: 18),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                state.selectedSpecialty ?? context.tr('search_results'),
                style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.textPrimary),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: state.specialties.length,
            itemBuilder: (context, index) {
              final specialty = state.specialties[index];
              final isSelected = state.selectedSpecialty == specialty;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: Text(SpecialtyUtils.getLocalizedName(context, specialty)),
                  selected: isSelected,
                  onSelected: (_) => context.read<DoctorCubit>().selectSpecialty(specialty),
                  selectedColor: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: BorderSide(color: isSelected ? AppColors.primary : AppColors.border.withValues(alpha: 0.5)),
                  ),
                  showCheckmark: false,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
