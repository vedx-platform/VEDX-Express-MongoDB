import 'package:flutter/material.dart';

enum GradingSystem {
  percentage(
    value: 'percentage',
    label: 'Percentage',
    description: 'Numerical score evaluated out of 100%',
    icon: Icons.percent,
  ),
  cgpa(
    value: 'cgpa',
    label: 'CGPA',
    description: 'Cumulative Grade Point Average (e.g. 10.0 scale)',
    icon: Icons.grade,
  ),
  grade(
    value: 'grade',
    label: 'Letter Grade',
    description: 'Letter grades (A+, A, B, C, F, etc.)',
    icon: Icons.rule,
  ),
  passFail(
    value: 'pass_fail',
    label: 'Pass / Fail',
    description: 'Binary pass or fail evaluation',
    icon: Icons.rule_folder,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const GradingSystem({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static GradingSystem fromValue(String? v) {
    return GradingSystem.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => GradingSystem.percentage,
    );
  }
}
