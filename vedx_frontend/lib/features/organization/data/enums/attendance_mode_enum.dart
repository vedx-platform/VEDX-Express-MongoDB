enum AttendanceMode {
  manual(value: 'manual', label: 'Manual'),
  qr(value: 'qr', label: 'QR'),
  gps(value: 'gps', label: 'GPS'),
  face(value: 'face', label: 'Face'),
  biometric(value: 'biometric', label: 'Biometric');

  final String value;
  final String label;

  const AttendanceMode({required this.value, required this.label});

  static AttendanceMode fromValue(String? v) {
    return AttendanceMode.values.firstWhere(
      (e) =>
          e.value == v ||
          e.name.toLowerCase() == v?.toLowerCase() ||
          e.value.toLowerCase() == v?.toLowerCase(),
      orElse: () => AttendanceMode.manual,
    );
  }
}
