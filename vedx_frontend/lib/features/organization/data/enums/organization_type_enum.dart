import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

enum OrganizationType {
  school(
    value: 'school',
    label: 'School',
    description:
        'K–12 education covering primary, secondary, and higher secondary classes with grades and sections.',
    color: AppColors.infoLight,
    icon: Icons.domain,
  ),
  college(
    value: 'college',
    label: 'College',
    description:
        'Higher education offering undergraduate, diploma, and professional degree programs.',
    color: AppColors.warningLight,
    icon: Icons.cast_for_education,
  ),
  university(
    value: 'university',
    label: 'University',
    description:
        'Higher education offering undergraduate, postgraduate, and doctoral programs across disciplines.',
    color: AppColors.primary500,
    icon: Icons.school,
  ),
  institute(
    value: 'institute',
    label: 'Institute',
    description:
        'Specialized education or training in technical, professional, vocational, or skill-based programs.',
    color: AppColors.successLight,
    icon: Icons.account_balance,
  ),
  coaching(
    value: 'coaching',
    label: 'Coaching',
    description:
        'Exam and goal-focused learning for competitive exams, entrance tests, and academic preparation.',
    color: AppColors.errorLight,
    icon: Icons.business,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const OrganizationType({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static OrganizationType fromValue(String? v) {
    return OrganizationType.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => OrganizationType.school,
    );
  }
}
