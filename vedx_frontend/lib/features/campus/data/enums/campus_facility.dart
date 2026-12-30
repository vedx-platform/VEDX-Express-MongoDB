import 'package:flutter/material.dart';

enum CampusFacility {
  library(
    value: "library",
    label: "Library",
    icon: Icons.local_library_outlined,
  ),
  laboratory(
    value: "laboratory",
    label: "Laboratory",
    icon: Icons.science_outlined,
  ),
  computerLab(
    value: "computer_lab",
    label: "Computer Lab",
    icon: Icons.computer_outlined,
  ),
  scienceLab(
    value: "science_lab",
    label: "Science Lab",
    icon: Icons.biotech_outlined,
  ),
  playground(
    value: "playground",
    label: "Playground",
    icon: Icons.sports_soccer_outlined,
  ),
  sportsComplex(
    value: "sports_complex",
    label: "Sports Complex",
    icon: Icons.sports_outlined,
  ),
  gymnasium(
    value: "gymnasium",
    label: "Gymnasium",
    icon: Icons.fitness_center_outlined,
  ),
  auditorium(
    value: "auditorium",
    label: "Auditorium",
    icon: Icons.theater_comedy_outlined,
  ),
  smartClassroom(
    value: "smart_classroom",
    label: "Smart Classroom",
    icon: Icons.settings_input_hdmi_outlined,
  ),
  wifi(value: "wifi", label: "Wi-Fi", icon: Icons.wifi_outlined),
  hostel(value: "hostel", label: "Hostel", icon: Icons.hotel_outlined),
  canteen(value: "canteen", label: "Canteen", icon: Icons.restaurant_outlined),
  medicalRoom(
    value: "medical_room",
    label: "Medical Room",
    icon: Icons.medical_services_outlined,
  ),
  security(value: "security", label: "Security", icon: Icons.security_outlined),
  cctv(value: "cctv", label: "CCTV", icon: Icons.videocam_outlined),
  parking(
    value: "parking",
    label: "Parking",
    icon: Icons.local_parking_outlined,
  ),
  garden(value: "garden", label: "Garden", icon: Icons.nature_people_outlined),
  swimmingPool(
    value: "swimming_pool",
    label: "Swimming Pool",
    icon: Icons.pool_outlined,
  ),
  conferenceRoom(
    value: "conference_room",
    label: "Conference Room",
    icon: Icons.meeting_room_outlined,
  ),
  staffRoom(
    value: "staff_room",
    label: "Staff Room",
    icon: Icons.people_alt_outlined,
  ),
  powerBackup(
    value: "power_backup",
    label: "Power Backup",
    icon: Icons.battery_charging_full_outlined,
  ),
  drinkingWater(
    value: "drinking_water",
    label: "Drinking Water",
    icon: Icons.local_drink_outlined,
  ),
  sanitation(
    value: "sanitation",
    label: "Sanitation",
    icon: Icons.clean_hands_outlined,
  ),
  disabledFriendly(
    value: "disabled_friendly",
    label: "Disabled Friendly",
    icon: Icons.accessible_outlined,
  );

  final String value;
  final String label;
  final IconData icon;

  const CampusFacility({
    required this.value,
    required this.label,
    required this.icon,
  });

  static CampusFacility? fromValue(String? v) {
    if (v == null) return null;
    try {
      return CampusFacility.values.firstWhere(
        (e) =>
            e.value == v ||
            e.name.toLowerCase() == v.toLowerCase() ||
            e.value.toLowerCase() == v.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}
