import 'package:flutter/material.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'dart:math' as math;

class PremiumAuthBackground extends StatelessWidget {
  final Widget child;

  const PremiumAuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Stack(
      children: [
        // Base Background
        Container(
          width: double.infinity,
          height: double.infinity,
          color: isDark ? AppColors.bgDark : AppColors.bgLight,
        ),

        // Decorative Shapes
        Positioned(
          top: -100,
          right: -100,
          child: _CircularBlob(
            size: 300,
            color: AppColors.primary.withValues(alpha: isDark ? 0.1 : 0.05),
          ),
        ),
        Positioned(
          top: size.height * 0.4,
          left: -150,
          child: _CircularBlob(
            size: 400,
            color: AppColors.primary.withValues(alpha: isDark ? 0.05 : 0.03),
          ),
        ),

        // Bottom Shape
        Positioned(
          bottom: -200,
          right: -100,
          child: Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.primaryLight.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Content
        child,
      ],
    );
  }
}

class _CircularBlob extends StatelessWidget {
  final double size;
  final Color color;

  const _CircularBlob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
    );
  }
}
