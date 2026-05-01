import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:tele_care/core/theme/app_colors.dart';
import 'package:tele_care/core/theme/app_text_styles.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
 import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tele_care/features/appointment/presentation/cubit/appointment_cubit.dart';
import 'package:tele_care/core/navigation/routes.dart';
import 'package:permission_handler/permission_handler.dart';

class VideoCallScreen extends StatefulWidget {
  final String callUrl;
  final String doctorName;
  final String? appointmentId;
  final bool isDoctor;
  final String? patientId;
  final String? patientName;
  final String? doctorId;
  final String? doctorSpecialization;

  const VideoCallScreen({
    super.key,
    required this.callUrl,
    required this.doctorName,
    this.appointmentId,
    this.isDoctor = false,
    this.patientId,
    this.patientName,
    this.doctorId,
    this.doctorSpecialization,
  });

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  bool _callStarted = false;

  @override
  void initState() {
    super.initState();
    _initController();
    _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();
    
    if (statuses[Permission.camera]!.isGranted && 
        statuses[Permission.microphone]!.isGranted) {
      
      // Intercept and rewrite URL to bypass meet.jit.si authentication requirement for old appointments
      String finalUrl = widget.callUrl;
      if (finalUrl.contains('meet.jit.si')) {
        finalUrl = finalUrl.replaceAll('meet.jit.si', 'meet.ffmuc.net');
        if (!finalUrl.contains('#config')) {
          finalUrl += '#config.prejoinPageEnabled=false';
        }
      } else if (!finalUrl.contains('#config')) {
        finalUrl += '#config.prejoinPageEnabled=false';
      }

      _controller.loadRequest(Uri.parse(finalUrl));
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('permissions_required_for_call')),
            action: SnackBarAction(
              label: context.tr('settings'),
              onPressed: () => openAppSettings(),
            ),
          ),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _initController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    _controller = WebViewController.fromPlatformCreationParams(
      params,
      onPermissionRequest: (request) async {
        debugPrint('WebView permission request for: ${request.types}');
        request.grant();
      },
    )
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() {
            _isLoading = false;
            _callStarted = true;
          }),
          onWebResourceError: (error) {
            debugPrint('WebView error: ${error.description}');
          },
        ),
      )
      ..setUserAgent("Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36");
      
      
      
    // Add platform specific configurations
    if (_controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (_controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }
  }

  void _endCall() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(widget.isDoctor ? context.tr('end_consultation') : context.tr('end_call'), style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(widget.isDoctor 
          ? context.tr('end_consultation_confirm') 
          : context.tr('end_call_confirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('cancel'), style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              
              if (widget.isDoctor && widget.appointmentId != null) {
                // Complete appointment in background
                context.read<AppointmentCubit>().completeAppointment(widget.appointmentId!);
                
                // Navigate to write prescription screen
                Navigator.pop(context); // Close video call screen
                Navigator.pushNamed(context, AppRoutes.writePrescription, arguments: {
                  'appointmentId': widget.appointmentId,
                  'doctorId': widget.doctorId ?? '',
                  'doctorName': widget.doctorName,
                  'doctorSpecialization': widget.doctorSpecialization ?? '',
                  'patientId': widget.patientId ?? '',
                  'patientName': widget.patientName ?? '',
                });
              } else {
                Navigator.pop(context); // Close video call screen
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(widget.isDoctor ? context.tr('complete_appointment') : context.tr('end'), style: const TextStyle(color: AppColors.surface)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.textPrimary,
      body: SafeArea(
        child: Stack(
          children: [
            // WebView for Jitsi Meet
            if (_callStarted || _isLoading)
              WebViewWidget(controller: _controller),

            // Waiting Screen (before call loads)
            if (!_callStarted)
              _buildWaitingScreen(),

            // Loading Indicator
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),

            // Top Bar
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.textPrimary.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.videocam_rounded, color: Colors.greenAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr('video_consultation'),
                            style: AppTextStyles.labelSmall.copyWith(color: AppColors.surface.withValues(alpha: 0.7)),
                          ),
                          Text(
                            widget.doctorName,
                            style: AppTextStyles.labelLarge.copyWith(color: AppColors.surface),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    // End Call Button
                    GestureDetector(
                      onTap: _endCall,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.call_end, color: AppColors.surface, size: 18),
                            const SizedBox(width: 6),
                            Text(context.tr('end'), style: const TextStyle(color: AppColors.surface, fontWeight: FontWeight.bold, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWaitingScreen() {
    return Container(
      color: const Color(0xFF1A1A2E),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated doctor icon
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary.withValues(alpha: 0.3),
                    AppColors.primary.withValues(alpha: 0.1),
                  ],
                ),
              ),
              child: const Icon(Icons.videocam_rounded, size: 50, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            Text(
              context.tr('connecting'),
              style: AppTextStyles.titleMedium.copyWith(color: AppColors.surface),
            ),
            const SizedBox(height: 8),
            Text(
              widget.doctorName,
              style: AppTextStyles.bodyLarge.copyWith(color: AppColors.surface.withValues(alpha: 0.7)),
            ),
            const SizedBox(height: 40),
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 3,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
