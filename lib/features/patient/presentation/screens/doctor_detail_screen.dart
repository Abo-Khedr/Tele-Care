import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:iconsax/iconsax.dart';

import 'dart:ui';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import 'package:tele_care/core/cubits/auth/auth_cubit.dart';
import 'package:tele_care/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:tele_care/core/theme/app_colors.dart';

class DoctorDetailScreen extends StatelessWidget {
  final Doctor doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(context),
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    _buildProfileCard(context),
                    const SizedBox(height: 32),
                    _buildBioSection(context),
                    const SizedBox(height: 32),
                    _buildInfoSection(context),
                    const SizedBox(height: 120), // Padding for bottom nav
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomActions(context),
    );
  }

  Widget _buildSliverAppBar(BuildContext context) {
    final hasImage = doctor.imageUrl.isNotEmpty;

    return SliverAppBar(
      expandedHeight: 280,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      elevation: 0,
      leading: _buildAppBarButton(
        context,
        icon: Icons.arrow_back_ios_new,
        onTap: () => Navigator.pop(context),
      ),
      actions: [
        _buildAppBarButton(
          context,
          icon: Iconsax.heart,
          onTap: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground, StretchMode.blurBackground],
        background: hasImage
            ? CachedNetworkImage(
                imageUrl: doctor.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppColors.primary.withValues(alpha: 0.1)),
                errorWidget: (context, url, error) => _buildInitialsBackground(context),
              )
            : _buildInitialsBackground(context),
      ),
    );
  }

  Widget _buildInitialsBackground(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary,
            AppColors.primary.withValues(alpha: 0.7),
          ],
        ),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.15),
          ),
          child: const Icon(Iconsax.user, size: 80, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAppBarButton(BuildContext context, {required IconData icon, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            color: Colors.black.withValues(alpha: 0.2),
            child: IconButton(
              icon: Icon(icon, color: Colors.white, size: 20),
              onPressed: onTap,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  doctor.name,
                  style: AppTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.w900),
                  textAlign: TextAlign.center,
                ),
              ),
              if (doctor.verified) ...[
                const SizedBox(width: 8),
                const Icon(Iconsax.verify5, color: AppColors.primary, size: 22),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              context.tr(doctor.specialization),
              style: AppTextStyles.labelLarge.copyWith(color: AppColors.primary, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBioSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.tr('about_me'), style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Text(
          doctor.description.isNotEmpty ? doctor.description : context.tr('no_description_added'),
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary, height: 1.6),
        ),
      ],
    );
  }

  Widget _buildInfoSection(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoItem(context, Iconsax.location, context.tr('address'), doctor.location),
          _buildDivider(),
          _buildInfoItem(context, Iconsax.wallet_money, context.tr('consultation_fee'), '${doctor.price?.toStringAsFixed(0) ?? "0"} ${context.tr("currency")}'),
          _buildDivider(),
          _buildInfoItem(context, Iconsax.timer_1, context.tr('working_hours'), doctor.workingHours),
        ],
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value.isNotEmpty && value != '--' && value != '---' ? value : context.tr('not_specified'), style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, color: AppColors.border.withValues(alpha: 0.5), indent: 16, endIndent: 16);
  }

  Widget _buildBottomActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Container(
            height: 56,
            width: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: IconButton(
              icon: const Icon(Iconsax.message_text, color: AppColors.primary, size: 26),
              onPressed: () {
                final currentUserId = context.read<AuthCubit>().state.currentUser?.uid;
                if (currentUserId != null) {
                  context.read<ChatCubit>().startChat(
                    currentUserId: currentUserId,
                    otherUserId: doctor.id,
                    patientId: currentUserId,
                    doctorId: doctor.id,
                    patientName: context.read<AuthCubit>().state.currentUser?.name ?? "Patient",
                    doctorName: doctor.name,
                  );
                  Navigator.pushNamed(context, AppRoutes.chatDetail, arguments: {
                    'chatId': '${currentUserId}_${doctor.id}',
                    'otherUserName': doctor.name,
                  });
                }
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: AppColors.primaryGradient,
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.bookAppointment, arguments: doctor);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  context.tr('book_appointment'),
                  style: AppTextStyles.labelLarge.copyWith(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
