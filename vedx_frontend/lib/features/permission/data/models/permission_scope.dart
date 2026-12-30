enum Scope {
  self(0, "Self"),
  campus(1, "Campus"),
  org(2, "Organization"),
  system(3, "System");

  final int value;
  final String label;

  const Scope(this.value, this.label);

  static Scope fromValue(int value) {
    return Scope.values.firstWhere(
      (e) => e.value == value,
      orElse: () => Scope.self,
    );
  }
}
