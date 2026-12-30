import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum OrganizationStatus {
  active(
    value: "active",
    label: "Active",
    description: "Fully operational with active memberships and campuses",
    color: AppColors.successLight,
    icon: Icons.check_circle,
  ),
  suspended(
    value: "suspended",
    label: "Suspended",
    description: "Temporarily restricted from administrative operations",
    color: AppColors.errorDark,
    icon: Icons.pause_circle,
  ),
  pending(
    value: "pending",
    label: "Pending",
    description: "Awaiting verification or configuration approval",
    color: AppColors.warningDark,
    icon: Icons.pending,
  ),
  closed(
    value: "closed",
    label: "Closed",
    description: "Permanently shut down organization operations",
    color: AppColors.errorDark,
    icon: Icons.block,
  ),
  deleted(
    value: "deleted",
    label: "Deleted",
    description: "Soft-deleted organization account",
    color: AppColors.errorDark,
    icon: Icons.delete_forever,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const OrganizationStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static OrganizationStatus fromValue(String? v) {
    return OrganizationStatus.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => OrganizationStatus.pending,
    );
  }
}
