import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/theme/app_colors.dart';

class SplashText extends StatelessWidget {
  final AnimationController fadeController;

  const SplashText({
    super.key,
    required this.fadeController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.5),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: fadeController,
            curve: Curves.easeOut,
          )),
          child: Text(
            context.tr('app_name'),
            style: AppTextStyles.headlineLarge.copyWith(
              color: AppColors.surfaceOf(context),
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  offset: const Offset(0, 2),
                  blurRadius: 10,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.5),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: fadeController,
            curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
          )),
          child: Text(
            context.tr('slogan'),
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.surfaceOf(context).withValues(alpha: 0.9),
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}
