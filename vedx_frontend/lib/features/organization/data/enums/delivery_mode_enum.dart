import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/base_colors.dart';

enum DeliveryMode {
  onsite(
    value: 'onsite',
    label: 'Onsite',
    description: 'Physical classroom & campus instruction',
    color: BaseColors.blue500,
    icon: Icons.location_on_outlined,
  ),
  online(
    value: 'online',
    label: 'Online',
    description: 'Virtual remote classes & digital learning',
    color: BaseColors.indigo500,
    icon: Icons.laptop_chromebook,
  ),
  hybrid(
    value: 'hybrid',
    label: 'Hybrid',
    description: 'Blended physical and online learning',
    color: BaseColors.purple500,
    icon: Icons.alt_route,
  );

  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const DeliveryMode({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  static DeliveryMode fromValue(String? v) {
    return DeliveryMode.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => DeliveryMode.onsite,
    );
  }
}
