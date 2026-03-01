import 'package:flutter/material.dart';

class ScheduleEntry {
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final String status; // 'Available', 'Outage', 'Possible Outage'
  final Color statusColor;

  ScheduleEntry({
    required this.startTime,
    required this.endTime,
    required this.status,
    required this.statusColor,
  });

  String get timeRange => '${startTime.format24()} - ${endTime.format24()}';
}

extension TimeOfDayExtension on TimeOfDay {
  String format24() {
    final hour = this.hour.toString().padLeft(2, '0');
    final minute = this.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
