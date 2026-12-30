enum DayOfWeek {
  monday(value: "monday", label: "Monday", shortLabel: "Mon"),
  tuesday(value: "tuesday", label: "Tuesday", shortLabel: "Tue"),
  wednesday(value: "wednesday", label: "Wednesday", shortLabel: "Wed"),
  thursday(value: "thursday", label: "Thursday", shortLabel: "Thu"),
  friday(value: "friday", label: "Friday", shortLabel: "Fri"),
  saturday(value: "saturday", label: "Saturday", shortLabel: "Sat"),
  sunday(value: "sunday", label: "Sunday", shortLabel: "Sun");

  final String value;
  final String label;
  final String shortLabel;

  const DayOfWeek({
    required this.value,
    required this.label,
    required this.shortLabel,
  });

  static DayOfWeek? fromString(String? value) {
    if (value == null) return null;
    return DayOfWeek.values.firstWhere(
      (e) => e.value.toLowerCase() == value.toLowerCase(),
      orElse: () => DayOfWeek.monday,
    );
  }
}
