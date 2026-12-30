import 'package:flutter/material.dart';

enum MaritalStatus {
  single(
    value: "single",
    label: "Single",
    description: "Unmarried / Single",
    icon: Icons.person,
  ),
  married(
    value: "married",
    label: "Married",
    description: "Currently married",
    icon: Icons.group,
  ),
  divorced(
    value: "divorced",
    label: "Divorced",
    description: "Legally divorced",
    icon: Icons.person_off,
  ),
  widowed(
    value: "widowed",
    label: "Widowed",
    description: "Widowed spouse",
    icon: Icons.person_outline,
  ),
  separated(
    value: "separated",
    label: "Separated",
    description: "Legally separated",
    icon: Icons.person_remove,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const MaritalStatus({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static MaritalStatus fromValue(String? v) {
    return MaritalStatus.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => MaritalStatus.single,
    );
  }
}
