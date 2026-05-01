import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class AnimatedHeartIcon extends StatelessWidget {
  final Animation<double> pulseAnimation;
  final Animation<double> scaleAnimation;

  const AnimatedHeartIcon({
    super.key,
    required this.pulseAnimation,
    required this.scaleAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: pulseAnimation.value,
      child: Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.15),
              blurRadius: 25,
              spreadRadius: 2,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Center(
          child: Transform.scale(
            scale: scaleAnimation.value,
            child: Icon(
              Icons.favorite,
              size: 55,
              color: Color(0xFF4A90E2),
            ),
          ),
        ),
      ),
    );
  }
}
