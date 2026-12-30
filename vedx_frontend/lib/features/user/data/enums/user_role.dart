import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum UserRole {
  superAdmin(
    value: "super_admin",
    label: "Super Admin",
    description: "Global system administrator with root privileges",
    color: AppColors.errorLight,
    icon: Icons.security,
  ),
  vedxEmployee(
    value: "vedx_employee",
    label: "VEDX Employee",
    description: "Internal VEDX platform staff member",
    color: AppColors.primary500,
    icon: Icons.badge,
  ),
  vedxUser(
    value: "vedx_user",
    label: "VEDX User",
    description: "Standard registered user account",
    color: AppColors.infoDark,
    icon: Icons.person,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const UserRole({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static UserRole fromValue(String? v) {
    return UserRole.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => UserRole.vedxUser,
    );
  }
}
