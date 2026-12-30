import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum UserStatus {
  active(
    value: "active",
    label: "Active",
    description: "Active account with full system access",
    color: AppColors.successLight,
    icon: Icons.check_circle,
  ),
  inactive(
    value: "inactive",
    label: "Inactive",
    description: "Inactive user account",
    color: AppColors.neutral500,
    icon: Icons.pause_circle,
  ),
  suspended(
    value: "suspended",
    label: "Suspended",
    description: "Temporarily suspended from logging in",
    color: AppColors.warningDark,
    icon: Icons.access_time_filled,
  ),
  blocked(
    value: "blocked",
    label: "Blocked",
    description: "Blocked user account due to policy violation",
    color: AppColors.errorDark,
    icon: Icons.block,
  ),
  deleted(
    value: "deleted",
    label: "Deleted",
    description: "Soft-deleted user profile",
    color: AppColors.neutral500,
    icon: Icons.delete_forever,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const UserStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static UserStatus fromValue(String? v) {
    return UserStatus.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => UserStatus.active,
    );
  }
}
