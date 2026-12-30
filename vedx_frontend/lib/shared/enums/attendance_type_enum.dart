import 'package:flutter/material.dart';

enum AttendanceType {
  daily(
    value: 'daily',
    label: 'Daily',
    description: 'Mark attendance once per day for the full day',
    icon: Icons.today,
  ),
  period(
    value: 'period',
    label: 'Period',
    description: 'Mark attendance per class period / subject lecture',
    icon: Icons.access_time,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const AttendanceType({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static AttendanceType fromValue(String? v) {
    return AttendanceType.values.firstWhere(
      (e) =>
          e.value == v ||
          e.value.toLowerCase() == v?.toLowerCase() ||
          e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => AttendanceType.daily,
    );
  }
}
