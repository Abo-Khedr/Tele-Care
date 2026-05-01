import 'package:flutter/material.dart';

class TimeSlot {
  final TimeOfDay time;
  final bool isBooked;

  TimeSlot({
    required this.time,
    this.isBooked = false,
  });
}
