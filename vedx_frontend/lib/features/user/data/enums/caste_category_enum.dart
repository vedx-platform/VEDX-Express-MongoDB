import 'package:flutter/material.dart';

enum CasteCategory {
  general(
    value: "general",
    label: "General (Open)",
    description: "Open / Unreserved category",
    icon: Icons.public,
  ),
  obc(
    value: "obc",
    label: "OBC",
    description: "Other Backward Class",
    icon: Icons.people_outline,
  ),
  sc(
    value: "sc",
    label: "SC",
    description: "Scheduled Caste",
    icon: Icons.diversity_3,
  ),
  st(
    value: "st",
    label: "ST",
    description: "Scheduled Tribe",
    icon: Icons.forest,
  ),
  ews(
    value: "ews",
    label: "EWS",
    description: "Economically Weaker Section",
    icon: Icons.account_balance_wallet,
  ),
  other(
    value: "other",
    label: "Other",
    description: "Other social / reservation categories",
    icon: Icons.more_horiz,
  );

  final String value;
  final String label;
  final String description;
  final IconData icon;

  const CasteCategory({
    required this.value,
    required this.label,
    required this.description,
    required this.icon,
  });

  static CasteCategory fromValue(String? v) {
    return CasteCategory.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => CasteCategory.general,
    );
  }
}
