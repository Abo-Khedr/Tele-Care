import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/navigation/routes.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import '../widgets/doctor_list_card.dart';
import '../widgets/doctor_card_skeleton.dart';
import '../widgets/doctor_search_field.dart';
import '../widgets/doctor_specialty_filter.dart';
import '../widgets/doctor_empty_state.dart';

class DoctorListScreen extends StatefulWidget {
  final String? initialSpecialty;
  final String? initialSearch;

  const DoctorListScreen({
    super.key,
    this.initialSpecialty,
    this.initialSearch,
  });

  @override
  State<DoctorListScreen> createState() => _DoctorListScreenState();
}

class _DoctorListScreenState extends State<DoctorListScreen> {
  late TextEditingController _searchController;
  String? _selectedSpecialty;
  List<Doctor> _filteredDoctors = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearch);
    _selectedSpecialty = widget.initialSpecialty;
    _applyFilters();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final allDoctors = context.read<DoctorCubit>().state.allDoctors;
    final query = _searchController.text.toLowerCase();
    
    setState(() {
      _filteredDoctors = allDoctors.where((d) {
        final matchesQuery = d.name.toLowerCase().contains(query) ||
            (d.specialization.toLowerCase().contains(query));
        final matchesSpec = _selectedSpecialty == null || d.specialization == _selectedSpecialty;
        return matchesQuery && matchesSpec;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        final specialties = state.specialties;
        final isLoading = state.isLoading && state.allDoctors.isEmpty;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: _buildAppBar(context),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DoctorSearchField(
                controller: _searchController,
                onChanged: (_) => _applyFilters(),
              ),
              DoctorSpecialtyFilter(
                specialties: specialties,
                selectedSpecialty: _selectedSpecialty,
                onSelected: (spec) {
                  setState(() {
                    _selectedSpecialty = spec;
                    _applyFilters();
                  });
                },
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  '${_filteredDoctors.length} ${context.tr('doctors_found')}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textLight,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: isLoading
                    ? _buildShimmerList()
                    : _filteredDoctors.isEmpty
                        ? const DoctorEmptyState()
                        : _buildDoctorsList(),
              ),
            ],
          ),
        );
      },
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: Text(
        _selectedSpecialty != null
            ? context.trSpecialty(_selectedSpecialty)
            : context.tr('doctors'),
        style: AppTextStyles.headlineSmall.copyWith(
          fontWeight: FontWeight.w900,
          color: AppColors.textPrimary,
        ),
      ),
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Iconsax.arrow_left, color: AppColors.textPrimary, size: 20),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      itemCount: 6,
      itemBuilder: (context, index) => const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: DoctorCardSkeleton(),
      ),
    );
  }

  Widget _buildDoctorsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      physics: const BouncingScrollPhysics(),
      itemCount: _filteredDoctors.length,
      itemBuilder: (context, index) {
        final doc = _filteredDoctors[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DoctorListCard(
            doctor: doc,
            onTap: () => Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: doc),
          ),
        );
      },
    );
  }
}
