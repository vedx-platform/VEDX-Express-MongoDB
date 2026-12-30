enum FileStatus {
  pending('pending'),
  uploaded('uploaded'),
  processed('processed'),
  failed('failed');

  final String value;
  const FileStatus(this.value);

  static FileStatus fromString(String? key) {
    return FileStatus.values.firstWhere(
      (e) =>
          e.value == key ||
          e.name.toLowerCase() == key?.toLowerCase() ||
          e.value.toLowerCase() == key?.toLowerCase(),
      orElse: () => FileStatus.pending,
    );
  }
}
