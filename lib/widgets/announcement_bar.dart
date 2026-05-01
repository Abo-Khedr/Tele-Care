import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';
import 'package:tele_care/features/announcements/data/models/announcement.dart';
import 'package:tele_care/features/announcements/data/repositories/announcement_repository.dart';

class AnnouncementBar extends StatefulWidget {
  const AnnouncementBar({super.key});

  @override
  State<AnnouncementBar> createState() => _AnnouncementBarState();
}

class _AnnouncementBarState extends State<AnnouncementBar> with SingleTickerProviderStateMixin {
  final _repository = AnnouncementRepository();
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;
  StreamSubscription? _subscription;
  List<Announcement> _announcements = [];
  int _currentIndex = 0;
  Timer? _rotationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _offsetAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _listenToAnnouncements();
  }

  void _listenToAnnouncements() {
    _subscription = _repository.getActiveAnnouncementsStream().listen((announcements) {
      if (mounted) {
        setState(() {
          _announcements = announcements;
          if (_announcements.isNotEmpty) {
            _controller.forward();
            _startRotation();
          }
        });
      }
    });
  }

  void _startRotation() {
    _rotationTimer?.cancel();
    if (_announcements.length > 1) {
      _rotationTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
        if (mounted) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % _announcements.length;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _subscription?.cancel();
    _rotationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_announcements.isEmpty) return const SizedBox.shrink();

    final announcement = _announcements[_currentIndex];
    final typeColors = {
      'info': Color(0xFFE3F2FD), // Light Blue
      'warning': Color(0xFFFFF3E0), // Light Orange
      'success': Color(0xFFE8F5E9), // Light Green
      'promotion': Color(0xFFF3E5F5), // Light Purple
    };

    final iconColors = {
      'info': Color(0xFF1E88E5),
      'warning': Color(0xFFFB8C00),
      'success': Color(0xFF43A047),
      'promotion': Color(0xFF8E24AA),
    };

    final typeIcons = {
      'info': Icons.info_rounded,
      'warning': Icons.warning_rounded,
      'success': Icons.check_circle_rounded,
      'promotion': Icons.local_offer_rounded,
    };

    final bgColor = typeColors[announcement.type] ?? Color(0xFFE3F2FD);
    final accentColor = iconColors[announcement.type] ?? Color(0xFF1E88E5);
    final icon = typeIcons[announcement.type] ?? Icons.info_rounded;

    return SlideTransition(
      position: _offsetAnimation,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    announcement.title,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: accentColor.withValues(alpha: 0.9), // Darker shade for text
                    ),
                  ),
                  Text(
                    announcement.message,
                    style: GoogleFonts.cairo(
                      fontSize: 12,
                      color: AppColors.textPrimary.withValues(alpha: 0.7),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (_announcements.length > 1)
              Row(
                children: List.generate(
                  _announcements.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? accentColor
                          : accentColor.withValues(alpha: 0.3),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
