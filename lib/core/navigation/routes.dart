class AppRoutes {
  // Auth
  static const String splash = '/';
  static const String authWrapper = '/auth';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String settings = '/settings';
  static const String changePassword = '/change-password';

  // Role Selection
  static const String roleSelection = '/role-selection';

  // Patient
  static const String patientHome = '/patient-home';
  static const String patientProfile = '/patient-profile';
  static const String doctorDetail = '/doctor-detail';
  static const String bookAppointment = '/book-appointment';

  // Doctor
  static const String doctorHome = '/doctor-home';
  static const String doctorList = '/doctor-list';
  static const String doctorProfile = '/doctor-profile';
  static const String editDoctorProfile = '/edit-doctor-profile';

  // Shared
  static const String chatList = '/chat-list';
  static const String chatDetail = '/chat-detail';
  static const String specializations = '/specializations';
  static const String appointmentDetail = '/appointment-detail';
  static const String videoCall = '/video-call';
  static const String writePrescription = '/write-prescription';
  static const String viewPrescription = '/view-prescription';
}
