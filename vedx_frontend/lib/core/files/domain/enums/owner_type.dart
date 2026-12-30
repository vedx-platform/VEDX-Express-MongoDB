enum OwnerType {
  user('user'),
  organization('organization');

  final String value;
  const OwnerType(this.value);

  static OwnerType fromString(String? key) {
    return OwnerType.values.firstWhere(
      (e) => e.value == key,
      orElse: () => OwnerType.user,
    );
  }
}
