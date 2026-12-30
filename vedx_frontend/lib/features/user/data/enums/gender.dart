import 'package:flutter/material.dart';

enum Gender {
  male(value: "male", label: "Male", icon: Icons.male),
  female(value: "female", label: "Female", icon: Icons.female),
  other(value: "other", label: "Other", icon: Icons.transgender);

  final String value;
  final String label;
  final IconData icon;

  const Gender({required this.value, required this.label, required this.icon});

  static Gender fromValue(String? v) {
    return Gender.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Gender.other,
    );
  }
}
