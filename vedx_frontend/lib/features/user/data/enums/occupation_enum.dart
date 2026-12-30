import 'package:flutter/material.dart';

enum Occupation {
  student(
    value: "student",
    label: "Student",
    description: "Currently enrolled in studies",
    icon: Icons.school,
  ),
  teacher(
    value: "teacher",
    label: "Teacher / Professor",
    description: "Educator or academic staff",
    icon: Icons.person_pin,
  ),
  governmentEmployee(
    value: "government_employee",
    label: "Government Employee",
    description: "Employed in public/government sector",
    icon: Icons.account_balance,
  ),
  privateEmployee(
    value: "private_employee",
    label: "Private Sector Employee",
    description: "Employed in a private company or corporate",
    icon: Icons.business_center,
  ),
  business(
    value: "business",
    label: "Business / Entrepreneur",
    description: "Owns or manages a business venture",
    icon: Icons.store,
  ),
  farmer(
    value: "farmer",
    label: "Farmer / Agriculture",
    description: "Engaged in agricultural work",
    icon: Icons.agriculture,
  ),
  labourer(
    value: "labourer",
    label: "Daily Wage / Labourer",
    description: "Daily wage or skilled labourer",
    icon: Icons.engineering,
  ),
  selfEmployed(
    value: "self_employed",
    label: "Self Employed / Freelancer",
    description: "Independent professional or consultant",
    icon: Icons.work,
  ),
  unemployed(
    value: "unemployed",
    label: "Unemployed",
    description: "Not currently employed",
    icon: Icons.person_search,
  ),
  retired(
    value: "retired",
    label: "Retired",
    description: "Retired from service",
    icon: Icons.elderly,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const Occupation({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static Occupation fromValue(String? v) {
    return Occupation.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Occupation.selfEmployed,
    );
  }
}
