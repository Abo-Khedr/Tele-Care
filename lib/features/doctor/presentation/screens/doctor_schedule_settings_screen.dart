import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../core/theme/app_colors.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import '../../../../../widgets/custom_app_bar.dart';
import '../widgets/save_button.dart';

class DoctorScheduleSettingsScreen extends StatefulWidget {
  const DoctorScheduleSettingsScreen({super.key});

  @override
  State<DoctorScheduleSettingsScreen> createState() => _DoctorScheduleSettingsScreenState();
}

class _DoctorScheduleSettingsScreenState extends State<DoctorScheduleSettingsScreen> {
  late TextEditingController _startTimeController;
  late TextEditingController _endTimeController;

  late TextEditingController _priceController;
  int _appointmentDuration = 30;
  List<int> _selectedDays = [];
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _startTimeController = TextEditingController();
    _endTimeController = TextEditingController();

    _priceController = TextEditingController();
    _loadScheduleData();
  }

  void _loadScheduleData() {
    final doctor = context.read<DoctorCubit>().state.mainDoctor;
    if (doctor != null) {
      _startTimeController.text = doctor.scheduleStartTime;
      _endTimeController.text = doctor.scheduleEndTime;

      _priceController.text = doctor.price?.toStringAsFixed(0) ?? '';
      setState(() {
        _selectedDays = List<int>.from(doctor.workingDays);
        _appointmentDuration = doctor.appointmentDuration;
      });
    }
  }

  @override
  void dispose() {
    _startTimeController.dispose();
    _endTimeController.dispose();

    _priceController.dispose();
    super.dispose();
  }

  Future<void> _saveSchedule() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final cubit = context.read<DoctorCubit>();
    final doctor = cubit.state.mainDoctor;
    
    if (doctor == null) return;

    final success = await cubit.updateDoctorProfile(
      price: double.tryParse(_priceController.text.trim()) ?? 0.0,
      workingDays: _selectedDays,
      scheduleStartTime: _startTimeController.text,
      scheduleEndTime: _endTimeController.text,
      appointmentDuration: _appointmentDuration,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('schedule_updated_success'), style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(24),
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('update_failed'), style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.all(24),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: context.tr('professional_info_settings')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              
              _buildSection(
                title: context.tr('consultation_price'),
                icon: Iconsax.wallet_money,
                child: TextFormField(
                  controller: _priceController,
                  keyboardType: TextInputType.number,
                  style: AppTextStyles.titleMedium.copyWith(fontWeight: FontWeight.w900),
                  decoration: InputDecoration(
                    hintText: context.tr('price_hint'),
                    suffixText: context.tr('currency'),
                    prefixIcon: const Icon(Iconsax.money_send, color: AppColors.primary),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: const BorderSide(color: AppColors.primary),
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                  validator: (value) => (value == null || value.isEmpty) ? context.tr('required_field') : null,
                ),
              ),
              
              const SizedBox(height: 24),

              _buildSection(
                title: context.tr('appointment_duration'),
                icon: Iconsax.timer_1,
                child: DropdownButtonFormField<int>(
                  value: _appointmentDuration,
                  items: [15, 30, 45, 60].map((d) => DropdownMenuItem(
                    value: d,
                    child: Text('$d ${context.tr('minutes')}', style: AppTextStyles.labelLarge.copyWith(fontWeight: FontWeight.bold)),
                  )).toList(),
                  onChanged: (value) => setState(() => _appointmentDuration = value ?? 30),
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.5)),
                    ),
                    filled: true,
                    fillColor: AppColors.background,
                  ),
                ),
              ),

              const SizedBox(height: 24),
              
              _buildSection(
                title: context.tr('daily_working_period'),
                icon: Iconsax.clock,
                child: Row(
                  children: [
                    Expanded(child: _buildTimePicker(context, _startTimeController, context.tr('from_hour'))),
                    const SizedBox(width: 16),
                    Expanded(child: _buildTimePicker(context, _endTimeController, context.tr('to_hour'))),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              _buildSection(
                title: context.tr('available_working_days'),
                icon: Iconsax.calendar_1,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 12,
                  children: [
                    for (int i = 1; i <= 7; i++) _buildDayChip(i),
                  ],
                ),
              ),
              
              const SizedBox(height: 48),
              SaveButton(
                isLoading: _isLoading,
                onPressed: _saveSchedule,
                text: context.tr('save_changes'),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildSection({required String title, required IconData icon, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 4, bottom: 16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppColors.softShadow,
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildTimePicker(BuildContext context, TextEditingController controller, String label) {
    return InkWell(
      onTap: () async {
        TimeOfDay initial = const TimeOfDay(hour: 9, minute: 0);
        try {
          final p = controller.text.split(':');
          if (p.length == 2) initial = TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
        } catch (_) {}
        
        final picked = await showTimePicker(
          context: context,
          initialTime: initial,
          builder: (context, child) {
            return Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ColorScheme.light(
                  primary: AppColors.primary,
                  onPrimary: AppColors.surface,
                  onSurface: AppColors.textPrimary,
                ),
              ),
              child: child!,
            );
          },
        );
        if (picked != null) {
          final h = picked.hour.toString().padLeft(2, '0');
          final m = picked.minute.toString().padLeft(2, '0');
          controller.text = '$h:$m';
          setState(() {});
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Iconsax.clock, size: 16, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  controller.text.isEmpty ? '--:--' : controller.text,
                  style: AppTextStyles.labelLarge.copyWith(
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDayChip(int dayIndex) {
    final isSelected = _selectedDays.contains(dayIndex);
    final dayNames = {
      1: context.tr('monday'),
      2: context.tr('tuesday'),
      3: context.tr('wednesday'),
      4: context.tr('thursday'),
      5: context.tr('friday'),
      6: context.tr('saturday'),
      7: context.tr('sunday')
    };
    
    return GestureDetector(
      onTap: () {
        setState(() {
          if (isSelected) {
            _selectedDays.remove(dayIndex);
          } else {
            _selectedDays.add(dayIndex);
            _selectedDays.sort();
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border.withValues(alpha: 0.5),
            width: 1.5,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Text(
          dayNames[dayIndex]!,
          style: AppTextStyles.labelMedium.copyWith(
            color: isSelected ? AppColors.surface : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w900 : FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
