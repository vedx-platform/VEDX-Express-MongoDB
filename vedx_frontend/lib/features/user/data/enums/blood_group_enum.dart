import 'package:flutter/material.dart';

enum BloodGroup {
  aPositive(value: "a_positive", label: "A+", icon: Icons.bloodtype),
  aNegative(value: "a_negative", label: "A-", icon: Icons.bloodtype),
  bPositive(value: "b_positive", label: "B+", icon: Icons.bloodtype),
  bNegative(value: "b_negative", label: "B-", icon: Icons.bloodtype),
  abPositive(value: "ab_positive", label: "AB+", icon: Icons.bloodtype),
  abNegative(value: "ab_negative", label: "AB-", icon: Icons.bloodtype),
  oPositive(value: "o_positive", label: "O+", icon: Icons.bloodtype),
  oNegative(value: "o_negative", label: "O-", icon: Icons.bloodtype),
  other(value: "other", label: "Other", icon: Icons.help_outline);

  final String value;
  final String label;
  final IconData icon;

  const BloodGroup({
    required this.value,
    required this.label,
    required this.icon,
  });

  static BloodGroup fromValue(String? v) {
    if (v == null) return BloodGroup.other;
    return BloodGroup.values.firstWhere(
      (e) =>
          e.value == v ||
          e.label == v ||
          e.name.toLowerCase() == v.toLowerCase() ||
          e.value.toLowerCase() == v.toLowerCase(),
      orElse: () => BloodGroup.other,
    );
  }
}
