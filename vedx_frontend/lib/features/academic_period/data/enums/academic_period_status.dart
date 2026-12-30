import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum AcademicPeriodStatus {
  upcoming(
    value: "upcoming",
    label: "Upcoming",
    description: "Period that is yet to start",
    color: AppColors.infoLight,
    icon: Icons.schedule,
  ),
  active(
    value: "active",
    label: "Active",
    description: "Currently ongoing period",
    color: AppColors.successLight,
    icon: Icons.play_circle_outline,
  ),
  completed(
    value: "completed",
    label: "Completed",
    description: "Period that has finished",
    color: AppColors.warningLight,
    icon: Icons.check_circle_outline,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const AcademicPeriodStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static AcademicPeriodStatus fromValue(String? v) {
    return AcademicPeriodStatus.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => AcademicPeriodStatus.upcoming,
    );
  }
}
