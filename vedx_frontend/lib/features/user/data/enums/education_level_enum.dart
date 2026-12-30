import 'package:flutter/material.dart';

enum EducationLevel {
  primary(
    'primary',
    'Primary School',
    'Primary school education (Grades 1-5)',
    Icons.child_care,
  ),
  secondary(
    'secondary',
    'Secondary School',
    'Secondary school education (Grades 6-10)',
    Icons.menu_book,
  ),
  higherSecondary(
    'higher_secondary',
    'Higher Secondary School',
    'Higher secondary / Intermediate education (Grades 11-12)',
    Icons.school_outlined,
  ),
  diploma(
    'diploma',
    'Diploma',
    'Polytechnic / Vocational diploma course',
    Icons.workspace_premium,
  ),
  undergraduate(
    'undergraduate',
    'Undergraduate',
    'Bachelor\'s degree (B.Tech, B.Sc, B.A, B.Com, etc.)',
    Icons.school,
  ),
  postgraduate(
    'postgraduate',
    'Postgraduate',
    'Master\'s degree (M.Tech, M.Sc, M.A, M.Com, MBA, etc.)',
    Icons.psychology,
  ),
  doctorate(
    'doctorate',
    'Doctorate',
    'Doctor of Philosophy (Ph.D) / Doctorate degree',
    Icons.military_tech,
  ),
  certification(
    'certification',
    'Certification',
    'Professional certification or diploma credential',
    Icons.verified,
  ),
  other(
    'other',
    'Other',
    'Other non-formal educational qualification',
    Icons.category,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const EducationLevel(this.value, this.label, this.description, this.icon);

  static EducationLevel? fromValue(String? value) {
    if (value == null) return null;
    return EducationLevel.values.firstWhere(
      (e) => e.value == value || e.name.toLowerCase() == value.toLowerCase(),
      orElse: () => EducationLevel.other,
    );
  }
}
