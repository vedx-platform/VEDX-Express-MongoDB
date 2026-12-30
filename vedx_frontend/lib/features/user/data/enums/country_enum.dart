enum CountryEnum {
  india(value: "INDIA", label: "India");

  final String value;
  final String label;

  const CountryEnum({required this.value, required this.label});

  static CountryEnum fromValue(String? v) {
    if (v == null || v.trim().isEmpty) return CountryEnum.india;
    final clean = v.trim().toLowerCase();
    return CountryEnum.values.firstWhere(
      (e) =>
          e.value.toLowerCase() == clean ||
          e.name.toLowerCase() == clean ||
          e.label.toLowerCase() == clean,
      orElse: () => CountryEnum.india,
    );
  }
}
