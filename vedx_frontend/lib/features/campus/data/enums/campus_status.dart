import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum CampusStatus {
  active(
    value: "active",
    label: "Active",
    description: "Active campus operational for students and staff",
    color: AppColors.successLight,
    icon: Icons.check_circle,
  ),
  inactive(
    value: "inactive",
    label: "Inactive",
    description: "Inactive or paused campus location",
    color: AppColors.warningDark,
    icon: Icons.pause_circle,
  ),
  closed(
    value: "closed",
    label: "Closed",
    description: "Permanently closed campus location",
    color: AppColors.errorDark,
    icon: Icons.cancel,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const CampusStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static CampusStatus fromValue(String? v) {
    return CampusStatus.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => CampusStatus.active,
    );
  }
}
