import 'package:flutter/material.dart';
import 'package:tele_care/features/chat/presentation/screens/chat_detail_screen.dart';
import 'package:tele_care/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:tele_care/features/settings/presentation/screens/settings_screen.dart';

import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/role_selection_screen.dart';
import '../../features/auth/presentation/screens/common/change_password_screen.dart';
import '../../features/patient/presentation/screens/patient_home_screen.dart';
import '../../features/patient/presentation/screens/patient_profile_screen.dart';
import '../../features/patient/presentation/screens/doctor_detail_screen.dart';
import '../../features/appointment/presentation/screens/book_appointment_screen.dart';
import '../../features/appointment/presentation/screens/video_call_screen.dart';
import '../../features/doctor/presentation/screens/doctor_dashboard_screen.dart';
import '../../features/doctor/presentation/screens/edit_doctor_profile_screen.dart';
import '../../features/patient/presentation/screens/doctor_list_screen.dart';
import '../../features/patient/presentation/screens/specializations_screen.dart';
import '../../features/appointment/presentation/screens/appointment_detail_screen.dart';
import '../../features/appointment/data/models/appointment.dart';
import '../../features/appointment/presentation/screens/write_prescription_screen.dart';
import '../../features/appointment/presentation/screens/view_prescription_screen.dart';
import '../../features/doctor/data/models/doctor.dart';
import 'routes.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    // Helper function for page transitions
    PageRoute buildRoute(Widget page, {bool fullScreenDialog = false}) {
      return MaterialPageRoute(
        builder: (_) => page,
        settings: settings,
        fullscreenDialog: fullScreenDialog,
      );
    }
    
    // Custom Slide Transition (Right to Left) for details pages
    PageRoute buildSlideRoute(Widget page) {
      return PageRouteBuilder(
        settings: settings,
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeOutQuart;

          var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
          var offsetAnimation = animation.drive(tween);

          return SlideTransition(position: offsetAnimation, child: child);
        },
      );
    }

    switch (settings.name) {
      // Auth & Core
      case AppRoutes.splash:
        return buildRoute(SplashScreen());
        
      case AppRoutes.login:
        return buildRoute(LoginScreen());

      case AppRoutes.register:
        return buildRoute(RegisterScreen());
        
      case AppRoutes.forgotPassword:
        return buildRoute(ForgotPasswordScreen());
        
      case AppRoutes.roleSelection:
        return buildRoute(const RoleSelectionScreen());
        
      case AppRoutes.changePassword:
        return buildRoute(ChangePasswordScreen());

      // Patient Routes
      case AppRoutes.patientHome:
        return buildRoute(PatientHomeScreen());
        
      case AppRoutes.patientProfile:
        return buildSlideRoute(PatientProfileScreen());
        
      case AppRoutes.doctorDetail:
        final doctor = settings.arguments as Doctor;
        return buildSlideRoute(DoctorDetailScreen(doctor: doctor));

      case AppRoutes.bookAppointment:
        final doctor = settings.arguments as Doctor;
        return buildRoute(BookAppointmentScreen(doctor: doctor), fullScreenDialog: true);

      case AppRoutes.appointmentDetail:
        final appointment = settings.arguments as Appointment;
        return buildSlideRoute(AppointmentDetailScreen(appointment: appointment));

      case AppRoutes.doctorList:
        final args = settings.arguments as Map<String, dynamic>?;
        return buildSlideRoute(
          DoctorListScreen(
            initialSpecialty: args?['specialty'],
            initialSearch: args?['search'],
          ),
        );

      case AppRoutes.specializations:
        return buildSlideRoute(const SpecializationsScreen());

    



      // Doctor Routes
      case AppRoutes.doctorHome:
        return buildRoute(DoctorDashboardScreen());
        
      case AppRoutes.editDoctorProfile:
        return buildRoute(EditDoctorProfileScreen());

      // Shared Routes
      case AppRoutes.chatList:
        return buildRoute(ChatListScreen());
        
      case AppRoutes.chatDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return buildSlideRoute(
          ChatDetailScreen(
            chatId: args['chatId'],
            otherName: args['otherName'],
            otherImage: args['otherImage'],
            otherId: args['otherId'],
          ),
        );

      case AppRoutes.settings:
        return buildSlideRoute(const SettingsScreen());

      case AppRoutes.videoCall:
        final args = settings.arguments as Map<String, dynamic>;
        return buildRoute(
          VideoCallScreen(
            callUrl: args['callUrl'],
            doctorName: args['doctorName'],
            appointmentId: args['appointmentId'],
            isDoctor: args['isDoctor'] ?? false,
            patientId: args['patientId'],
            patientName: args['patientName'],
            doctorId: args['doctorId'],
            doctorSpecialization: args['doctorSpecialization'],
          ),
          fullScreenDialog: true,
        );

      case AppRoutes.writePrescription:
        final args = settings.arguments as Map<String, dynamic>;
        return buildRoute(
          WritePrescriptionScreen(
            appointmentId: args['appointmentId'],
            doctorId: args['doctorId'],
            doctorName: args['doctorName'],
            doctorSpecialization: args['doctorSpecialization'] ?? '',
            patientId: args['patientId'],
            patientName: args['patientName'],
          ),
          fullScreenDialog: true,
        );

      case AppRoutes.viewPrescription:
        final appointmentId = settings.arguments as String;
        return buildSlideRoute(ViewPrescriptionScreen(appointmentId: appointmentId));

      default:
        return buildRoute(
          Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
