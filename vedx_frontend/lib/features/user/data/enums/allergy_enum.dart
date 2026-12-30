import 'package:flutter/material.dart';

enum Allergy {
  none(value: "none", label: "No Allergies", icon: Icons.check_circle_outline),
  peanuts(value: "peanuts", label: "Peanuts", icon: Icons.warning_amber),
  milk(value: "milk", label: "Dairy / Milk", icon: Icons.local_drink),
  eggs(value: "eggs", label: "Eggs", icon: Icons.egg),
  treeNuts(value: "tree_nuts", label: "Tree Nuts", icon: Icons.park),
  soy(value: "soy", label: "Soy / Soybeans", icon: Icons.grain),
  wheat(value: "wheat", label: "Wheat / Gluten", icon: Icons.grass),
  fish(value: "fish", label: "Fish", icon: Icons.set_meal),
  shellfish(value: "shellfish", label: "Shellfish", icon: Icons.water),
  latex(value: "latex", label: "Latex", icon: Icons.medical_services_outlined),
  pollen(value: "pollen", label: "Pollen", icon: Icons.filter_vintage),
  dust(value: "dust", label: "Dust / Dust Mites", icon: Icons.air),
  pets(value: "pets", label: "Pet Dander", icon: Icons.pets),
  medicine(
    value: "medicine",
    label: "Medication / Drug Allergy",
    icon: Icons.medication,
  ),
  other(value: "other", label: "Other Allergies", icon: Icons.help_outline);

  final String value;
  final String label;
  final IconData icon;

  const Allergy({required this.value, required this.label, required this.icon});

  static Allergy fromValue(String? v) {
    return Allergy.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => Allergy.none,
    );
  }
}
