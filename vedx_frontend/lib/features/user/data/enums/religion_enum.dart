import 'package:flutter/material.dart';

enum ReligionEnum {
  hindu(value: "hindu", label: "Hindu", icon: Icons.self_improvement),
  muslim(value: "muslim", label: "Muslim", icon: Icons.self_improvement),
  christian(
    value: "christian",
    label: "Christian",
    icon: Icons.self_improvement,
  ),
  sikh(value: "sikh", label: "Sikh", icon: Icons.self_improvement),
  buddhist(value: "buddhist", label: "Buddhist", icon: Icons.self_improvement),
  jain(value: "jain", label: "Jain", icon: Icons.self_improvement),
  jewish(value: "jewish", label: "Jewish", icon: Icons.self_improvement),
  atheist(value: "atheist", label: "Atheist", icon: Icons.self_improvement),
  other(value: "other", label: "Other", icon: Icons.self_improvement);

  final String value;
  final String label;
  final IconData icon;

  const ReligionEnum({
    required this.value,
    required this.label,
    required this.icon,
  });

  static ReligionEnum fromValue(String? v) {
    return ReligionEnum.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => ReligionEnum.other,
    );
  }
}
