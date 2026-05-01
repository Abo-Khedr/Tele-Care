import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:iconsax/iconsax.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import '../../../../../widgets/custom_app_bar.dart';
import '../../../../../core/theme/app_colors.dart';

import '../widgets/doctor_profile_form.dart';
import '../widgets/save_button.dart';
import 'package:image_picker/image_picker.dart';

class EditDoctorProfileScreen extends StatefulWidget {
  const EditDoctorProfileScreen({super.key});

  @override
  State<EditDoctorProfileScreen> createState() => _EditDoctorProfileScreenState();
}

class _EditDoctorProfileScreenState extends State<EditDoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _specializationController;
  late final TextEditingController _experienceController;
  late final TextEditingController _phoneController;
  late final TextEditingController _locationController;
  late final TextEditingController _bioController;
  late final TextEditingController _priceController;

  bool _isLoading = false;
  File? _imageFile;
  


  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _specializationController = TextEditingController();
    _experienceController = TextEditingController();
    _phoneController = TextEditingController();
    _locationController = TextEditingController();
    _bioController = TextEditingController();
    _priceController = TextEditingController();
    _loadDoctorData();
  }

  void _loadDoctorData() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final doctorCubit = context.read<DoctorCubit>();
      final doctor = doctorCubit.state.mainDoctor;
      if (doctor != null) {
        _nameController.text = doctor.name;
        _specializationController.text = doctor.specialization;
        _experienceController.text = doctor.experience;
        _phoneController.text = doctor.phone;
        _locationController.text = doctor.location;
        _bioController.text = doctor.description;
        _priceController.text = doctor.price?.toStringAsFixed(0) ?? '';

      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _specializationController.dispose();
    _experienceController.dispose();
    _phoneController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    final doctorCubit = context.read<DoctorCubit>();
    
    final success = await doctorCubit.updateDoctorProfile(
      name: _nameController.text.trim(),
      specialization: _specializationController.text.trim(),
      experience: _experienceController.text.trim(),
      phone: _phoneController.text.trim(),
      location: _locationController.text.trim(),
      description: _bioController.text.trim(),
      price: double.tryParse(_priceController.text.trim()) ?? 0.0,
      imageFile: _imageFile,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (success) {
      _showSuccessMessage();
      Navigator.pop(context);
    } else {
      _showErrorMessage(doctorCubit.state.errorMessage);
    }
  }

  void _showSuccessMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('profile_updated_success')),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _showErrorMessage(String? error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(error ?? context.tr('profile_update_failed')),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: CustomAppBar(
        title: context.tr('edit_profile'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),
            _buildProfileImage(),
            const SizedBox(height: 40),
            DoctorProfileForm(
              formKey: _formKey,
              nameController: _nameController,
              specializationController: _specializationController,
              experienceController: _experienceController,
              phoneController: _phoneController,
              locationController: _locationController,
              bioController: _bioController,
              priceController: _priceController,
            ),
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SaveButton(
                isLoading: _isLoading,
                onPressed: _saveProfile,
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileImage() {
    return Center(
      child: GestureDetector(
        onTap: _pickImage,
        child: Stack(
          children: [
            Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.surface, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(65),
                child: _imageFile != null
                    ? Image.file(_imageFile!, fit: BoxFit.cover)
                    : BlocBuilder<DoctorCubit, DoctorState>(
                        builder: (context, state) {
                          final imageUrl = state.mainDoctor?.imageUrl ?? '';
                          if (imageUrl.isNotEmpty) {
                            return Image.network(imageUrl, fit: BoxFit.cover);
                          }
                          return Container(
                            color: AppColors.grey100,
                            child: const Icon(Iconsax.user, size: 50, color: AppColors.textLight),
                          );
                        },
                      ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 3),
                ),
                child: const Icon(Iconsax.camera, color: AppColors.surface, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
