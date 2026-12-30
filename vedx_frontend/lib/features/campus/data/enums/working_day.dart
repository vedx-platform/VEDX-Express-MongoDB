import 'package:flutter/material.dart';

enum WorkingDay {
  monday(value: "monday", label: "Monday", icon: Icons.calendar_today_outlined),
  tuesday(
    value: "tuesday",
    label: "Tuesday",
    icon: Icons.calendar_today_outlined,
  ),
  wednesday(
    value: "wednesday",
    label: "Wednesday",
    icon: Icons.calendar_today_outlined,
  ),
  thursday(
    value: "thursday",
    label: "Thursday",
    icon: Icons.calendar_today_outlined,
  ),
  friday(value: "friday", label: "Friday", icon: Icons.calendar_today_outlined),
  saturday(
    value: "saturday",
    label: "Saturday",
    icon: Icons.event_available_outlined,
  ),
  sunday(value: "sunday", label: "Sunday", icon: Icons.weekend_outlined);

  final String value;
  final String label;
  final IconData icon;

  const WorkingDay({
    required this.value,
    required this.label,
    required this.icon,
  });

  static WorkingDay? fromValue(String? v) {
    if (v == null) return null;
    return WorkingDay.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v.toLowerCase() ||
          e.value.toLowerCase() == v.toLowerCase(),
      orElse: () => WorkingDay.monday,
    );
  }
}
