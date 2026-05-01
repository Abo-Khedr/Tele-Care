import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Avatar widget that displays user image or initials
/// with a dynamic background color.
class UserAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final double size;
  final double fontSize;

  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 60,
    this.fontSize = 20,
  });

  @override
  Widget build(BuildContext context) {
    // If image exists
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.1),
              blurRadius: 5,
            ),
          ],
        ),
        child: ClipOval(
          child: CachedNetworkImage(
            imageUrl: imageUrl!,
            fit: BoxFit.cover,
            placeholder: (context, url) => _buildInitialsAvatar(),
            errorWidget: (context, url, error) => _buildInitialsAvatar(),
          ),
        ),
      );
    }

    // If no image: show initials
    return _buildInitialsAvatar();
  }

  Widget _buildInitialsAvatar() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getColorFromName(name),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.1),
            blurRadius: 5,
          ),
        ],
      ),
      child: Center(
        child: Text(
          _getInitials(name),
          style: TextStyle(
            color: AppColors.surface,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return '?';
    
    final parts = name.trim().split(' ');
    
    if (parts.length >= 2) {
      // First letter of first name + first letter of second name
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else {
      // Just first two letters
      return name.length >= 2 
        ? name.substring(0, 2).toUpperCase() 
        : name[0].toUpperCase();
    }
  }

  Color _getColorFromName(String name) {
    // Curated color palette
    final colors = [
      Color(0xFF4A90E2), // Blue
      Color(0xFFEF5350), // Red
      Color(0xFF66BB6A), // Green
      Color(0xFFFF7043), // Orange
      Color(0xFF9C27B0), // Purple
      Color(0xFF26A69A), // Teal
      Color(0xFFFFA726), // Light Orange
      Color(0xFF5C6BC0), // Dark Blue
    ];

    // Use hash code for consistent color per name
    final hash = name.hashCode % colors.length;
    return colors[hash.abs()];
  }
}
