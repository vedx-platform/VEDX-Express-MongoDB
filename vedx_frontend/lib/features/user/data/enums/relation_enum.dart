import 'package:flutter/material.dart';

enum Relation {
  father(value: "father", label: "Father", icon: Icons.man),
  mother(value: "mother", label: "Mother", icon: Icons.woman),
  brother(value: "brother", label: "Brother", icon: Icons.boy),
  sister(value: "sister", label: "Sister", icon: Icons.girl),
  spouse(value: "spouse", label: "Spouse", icon: Icons.favorite),
  guardian(value: "guardian", label: "Guardian", icon: Icons.shield),
  friend(value: "friend", label: "Friend", icon: Icons.person_add),
  relative(value: "relative", label: "Relative", icon: Icons.family_restroom),
  husband(value: "husband", label: "Husband", icon: Icons.man_outlined),
  wife(value: "wife", label: "Wife", icon: Icons.woman_outlined);

  final String value;
  final String label;
  final IconData icon;

  const Relation({
    required this.value,
    required this.label,
    required this.icon,
  });

  static Relation fromValue(String? v) {
    return Relation.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Relation.guardian,
    );
  }
}
