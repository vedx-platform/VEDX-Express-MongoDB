enum FileVisibility {
  public('public'),
  private('private');

  final String value;
  const FileVisibility(this.value);

  static FileVisibility fromString(String? key) {
    return FileVisibility.values.firstWhere(
      (e) =>
          e.value == key ||
          e.name.toLowerCase() == key?.toLowerCase() ||
          e.value.toLowerCase() == key?.toLowerCase(),
      orElse: () => FileVisibility.private,
    );
  }
}
