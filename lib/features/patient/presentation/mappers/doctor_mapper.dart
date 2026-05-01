import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/localization/app_localizations.dart';
import 'package:tele_care/features/doctor/data/models/doctor.dart';
import '../models/doctor_card_view_data.dart';

class DoctorMapper {
  static DoctorCardViewData toViewData(BuildContext context, Doctor doctor) {
    return DoctorCardViewData(
      id: doctor.id,
      name: doctor.name,
      imageUrl: doctor.imageUrl,
      specialization: context.trSpecialty(doctor.specialization),
      rating: doctor.rating,
      verified: doctor.verified,
      experience: '${doctor.experience.isNotEmpty ? doctor.experience : "5"} ${context.tr('experience_label')}',
      price: '${doctor.price?.toStringAsFixed(0) ?? "200"} ${context.tr('price_currency')}',
      location: doctor.location,
    );
  }
}

