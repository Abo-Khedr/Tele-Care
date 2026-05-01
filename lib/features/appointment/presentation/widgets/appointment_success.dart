import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import '../../../../core/theme/app_colors.dart';

class AppointmentSuccess extends StatelessWidget {
  final DateTime selectedDate;
  final TimeOfDay? selectedTime;
  final String selectedType;
  final String doctorName;
  final VoidCallback onGoToAppointments;
  final VoidCallback onGoHome;

  const AppointmentSuccess({
    super.key,
    required this.selectedDate,
    required this.selectedTime,
    required this.selectedType,
    required this.doctorName,
    required this.onGoToAppointments,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(height: 40),
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Color(0xFFE8F5E9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.check, size: 50, color: Colors.green),
                ),
                SizedBox(height: 32),
                Text(
                  'تم تأكيد الحجز!',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                SizedBox(height: 16),
                Text(
                  'تم حجز موعدك مع $doctorName بنجاح',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                SizedBox(height: 40),
                
                // Appointment Details Card
                Container(
                  padding: EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      _buildSuccessRow(
                        icon: Icons.calendar_today,
                        label: 'التاريخ',
                        value: intl.DateFormat('EEEE, d MMMM yyyy', 'ar').format(selectedDate),
                        iconBg: Color(0xFFE3F2FD),
                        iconColor: Color(0xFF4A90E2),
                      ),
                      SizedBox(height: 20),
                      _buildSuccessRow(
                        icon: Icons.access_time,
                        label: 'الوقت',
                        value: selectedTime?.format(context) ?? '',
                        iconBg: Color(0xFFE8F5E9),
                        iconColor: Colors.green,
                      ),
                      SizedBox(height: 20),
                      _buildSuccessRow(
                        icon: (selectedType == 'chat' || selectedType == 'محادثة نصية') ? Icons.chat_bubble_outline_rounded : Icons.videocam_rounded,
                        label: 'النوع',
                        value: selectedType == 'video' ? 'مكالمة فيديو' : (selectedType == 'chat' ? 'محادثة نصية' : selectedType),
                        iconBg: Color(0xFFF3E5F5),
                        iconColor: Colors.purple,
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 40),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: onGoToAppointments,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF4A90E2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'عرض مواعيدي',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),
                SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      onGoHome();
                      // Reload appointments handled by parent
                    },
                    icon: Icon(Icons.home, color: Color(0xFF2D3436)),
                    label: Text(
                      'العودة للرئيسية',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessRow({
    required IconData icon,
    required String label,
    required String value,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(color: Color(0xFF636E72), fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  color: Color(0xFF2D3436),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
      ],
    );
  }
}
