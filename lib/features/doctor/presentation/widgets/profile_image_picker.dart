import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_cubit.dart';
import 'package:tele_care/features/doctor/presentation/cubit/doctor_state.dart';
import '../../../../../core/theme/app_colors.dart';

class ProfileImagePicker extends StatelessWidget {
  final File? selectedImage;
  final VoidCallback onImagePick;

  const ProfileImagePicker({
    super.key,
    required this.selectedImage,
    required this.onImagePick,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surfaceOf(context), width: 4),
              boxShadow: AppColors.cardShadowOf(context),
            ),
            child: ClipOval(
              child: selectedImage != null
                  ? Image.file(
                      selectedImage!,
                      fit: BoxFit.cover,
                    )
                  : BlocBuilder<DoctorCubit, DoctorState>(
                      builder: (context, state) {
                        final doctor = state.mainDoctor;
                        if (doctor?.imageUrl.isNotEmpty == true) {
                          return CachedNetworkImage(
                            imageUrl: doctor!.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.surfaceOf(context),
                              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: AppColors.surfaceOf(context),
                              child: Icon(Icons.person, size: 60, color: AppColors.textSecondaryOf(context)),
                            ),
                          );
                        }
                        return Container(
                          color: AppColors.surfaceOf(context),
                          child: Icon(Icons.person, size: 60, color: AppColors.primary),
                        );
                      },
                    ),
            ),
          ),
          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: onImagePick,
              child: Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surfaceOf(context), width: 2),
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: AppColors.surface,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Future<File?> showImageSourcePicker(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    File? selectedImage;

    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(Icons.photo_library, color: AppColors.primary),
              title: Text('اختيار من المعرض', style: TextStyle(color: AppColors.textPrimaryOf(context))),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );
                if (image != null) {
                  selectedImage = File(image.path);
                }
              },
            ),
            ListTile(
              leading: Icon(Icons.camera_alt, color: AppColors.primary),
              title: Text('التقاط صورة', style: TextStyle(color: AppColors.textPrimaryOf(context))),
              onTap: () async {
                Navigator.pop(context);
                final XFile? image = await picker.pickImage(
                  source: ImageSource.camera,
                  imageQuality: 80,
                );
                if (image != null) {
                  selectedImage = File(image.path);
                }
              },
            ),
          ],
        ),
      ),
    );

    return selectedImage;
  }
}
