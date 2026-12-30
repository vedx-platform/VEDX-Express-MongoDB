import 'package:flutter/material.dart';

enum Nationality {
  indian(
    value: "indian",
    label: "Indian",
    description: "Citizen of the Republic of India",
    icon: Icons.flag,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const Nationality({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static Nationality fromValue(String? v) {
    return Nationality.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Nationality.indian,
    );
  }
}
