import 'package:flutter/material.dart';

enum ScoreType {
  percentage(
    value: 'percentage',
    label: 'Percentage (%)',
    description: 'Score as a percentage out of 100',
    icon: Icons.percent,
  ),
  cgpa(
    value: 'cgpa',
    label: 'CGPA',
    description: 'Cumulative Grade Point Average',
    icon: Icons.grade,
  ),
  grade(
    value: 'grade',
    label: 'Grade / Letter',
    description: 'Letter grade (e.g. A+, A, B, etc.)',
    icon: Icons.assignment_turned_in,
  ),
  none(
    value: 'none',
    label: 'Not Applicable',
    description: 'No score or grading applicable',
    icon: Icons.not_interested,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const ScoreType({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static ScoreType fromValue(String? v) {
    if (v == null) return ScoreType.none;
    return ScoreType.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v.toLowerCase(),
      orElse: () => ScoreType.none,
    );
  }
}
