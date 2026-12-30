import 'package:flutter/material.dart';

enum Qualification {
  none(
    value: "none",
    label: "No Formal Education",
    description: "No formal schooling",
    icon: Icons.not_interested,
  ),
  primary(
    value: "primary",
    label: "Primary (1-5)",
    description: "Primary school education",
    icon: Icons.child_care,
  ),
  secondary(
    value: "secondary",
    label: "Secondary (6-10)",
    description: "Secondary / Middle school",
    icon: Icons.menu_book,
  ),
  highSchool(
    value: "high_school",
    label: "High School (11-12)",
    description: "Higher secondary education",
    icon: Icons.school_outlined,
  ),
  diploma(
    value: "diploma",
    label: "Diploma",
    description: "Vocational or technical diploma",
    icon: Icons.workspace_premium,
  ),
  graduate(
    value: "graduate",
    label: "Graduate (Bachelor's)",
    description: "Bachelor's degree completed",
    icon: Icons.school,
  ),
  postGraduate(
    value: "post_graduate",
    label: "Post Graduate (Master's)",
    description: "Master's degree completed",
    icon: Icons.psychology,
  ),
  doctorate(
    value: "doctorate",
    label: "Doctorate (Ph.D)",
    description: "Ph.D or higher degree",
    icon: Icons.military_tech,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const Qualification({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static Qualification fromValue(String? v) {
    return Qualification.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Qualification.highSchool,
    );
  }
}
