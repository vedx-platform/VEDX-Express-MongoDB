import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum MembershipStatus {
  invited(
    value: "invited",
    label: "Invited",
    description: "User has been invited to join but hasn't accepted yet",
    color: AppColors.warningDark,
    icon: Icons.email_outlined,
  ),
  pending(
    value: "pending",
    label: "Pending",
    description: "User has accepted the invitation and is pending review",
    color: AppColors.warningDark,
    icon: Icons.pending_outlined,
  ),
  rejected(
    value: "rejected",
    label: "Rejected",
    description: "User rejected the invitation",
    color: AppColors.errorDark,
    icon: Icons.highlight_off,
  ),
  active(
    value: "active",
    label: "Active",
    description: "User is an active membership with full access",
    color: AppColors.successLight,
    icon: Icons.check_circle_outline,
  ),
  suspended(
    value: "suspended",
    label: "Suspended",
    description: "User's membership is temporarily suspended",
    color: AppColors.errorDark,
    icon: Icons.pause_circle_outline,
  ),
  revoked(
    value: "revoked",
    label: "Revoked",
    description: "User's membership has been permanently revoked",
    color: AppColors.errorDark,
    icon: Icons.cancel_outlined,
  ),
  deleted(
    value: "deleted",
    label: "Deleted",
    description: "User's membership has been deleted",
    color: AppColors.neutral500,
    icon: Icons.delete_forever,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const MembershipStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static MembershipStatus fromValue(String? v) {
    return MembershipStatus.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => MembershipStatus.invited,
    );
  }

  String getDetailedDescription() {
    switch (this) {
      case MembershipStatus.invited:
        return "This user has received an invitation but hasn't accepted it. They can accept the invitation to become an active membership.";
      case MembershipStatus.pending:
        return "This user accepted the invitation and is awaiting review.";
      case MembershipStatus.rejected:
        return "This user rejected the invitation.";
      case MembershipStatus.active:
        return "This user has accepted the invitation and has full access to the platform. They can use all features according to their role.";
      case MembershipStatus.suspended:
        return "This user's access has been temporarily suspended. They cannot access the platform until the suspension is lifted.";
      case MembershipStatus.revoked:
        return "This user's membership has been permanently terminated. They cannot regain access unless a new invitation is sent.";
      case MembershipStatus.deleted:
        return "This user's membership has been permanently deleted. They cannot access the platform again.";
    }
  }
}
