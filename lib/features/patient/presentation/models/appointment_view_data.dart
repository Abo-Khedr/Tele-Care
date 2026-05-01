import 'package:flutter/material.dart';

class AppointmentViewData {
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialization;
  final String? doctorImageUrl;
  final String status;
  final String statusText;
  final Color statusColor;
  final String formattedDate;
  final String formattedTime;
  final String typeLabel;
  final bool isToday;
  final bool canCancel;
  final bool canChat;
  final bool canViewRecords;
  final String? verificationPin;

  AppointmentViewData({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialization,
    this.doctorImageUrl,
    required this.status,
    required this.statusText,
    required this.statusColor,
    required this.formattedDate,
    required this.formattedTime,
    required this.typeLabel,
    required this.isToday,
    required this.canCancel,
    required this.canChat,
    required this.canViewRecords,
    this.verificationPin,
  });
}
