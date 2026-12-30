import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_template.dart';

enum ProfileType { employee, student, none }

enum MembershipRole {
  organizationAdmin(
    value: "organization_admin",
    label: "Organization Admin",
    description: "Full control over organization settings and campuses",
    color: AppColors.successLight,
    icon: Icons.apartment,
  ),
  campusAdmin(
    value: "campus_admin",
    label: "Campus Admin",
    description: "Administrative management for a specific campus",
    color: AppColors.successLight,
    icon: Icons.domain,
  ),
  principal(
    value: "principal",
    label: "Principal",
    description: "Academic and institutional head of campus",
    color: AppColors.warningDark,
    icon: Icons.school,
  ),
  teacher(
    value: "teacher",
    label: "Teacher",
    description: "Instructs classes, manages attendance and grading",
    color: AppColors.primary500,
    icon: Icons.menu_book,
  ),
  driver(
    value: "driver",
    label: "Driver",
    description: "Manages student transportation and route tracking",
    color: AppColors.neutral600,
    icon: Icons.directions_bus,
  ),
  accountant(
    value: "accountant",
    label: "Accountant",
    description: "Manages fee structures, invoicing, and finance",
    color: AppColors.successLight,
    icon: Icons.calculate,
  ),
  librarian(
    value: "librarian",
    label: "Librarian",
    description: "Manages library catalog, issues, and returns",
    color: AppColors.infoDark,
    icon: Icons.library_books,
  ),
  staff(
    value: "staff",
    label: "Staff",
    description: "General non-teaching administrative staff",
    color: AppColors.neutral500,
    icon: Icons.groups,
  ),
  student(
    value: "student",
    label: "Student",
    description: "Enrolled learner attending classes",
    color: AppColors.primary500,
    icon: Icons.school_outlined,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const MembershipRole({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static MembershipRole fromValue(String? v) {
    return MembershipRole.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => MembershipRole.staff,
    );
  }

  ProfileType get profileType {
    if (this == MembershipRole.student) return ProfileType.student;
    return ProfileType.employee;
  }

  bool get requiresEmployeeDetails => profileType == ProfileType.employee;
  bool get requiresStudentDetails => profileType == ProfileType.student;

  /// Returns the default [Permission] list for this category using the
  /// permission template. Maps RoleCategory → MembershipRole by shared value string.
  List<Permission> get templatePermissions {
    final membershipRole = MembershipRole.fromValue(value);
    final maskStr = getTemplatePermissionsForCategory(
      membershipRole,
      PermissionCategory.membership,
    );
    return Permission.fromString(maskStr);
  }
}
