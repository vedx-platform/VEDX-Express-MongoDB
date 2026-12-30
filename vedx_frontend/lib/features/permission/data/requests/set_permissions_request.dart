/// Strongly typed request payload for updating permission strings.
class SetPermissionsRequest {
  final String permissions;

  const SetPermissionsRequest({required this.permissions});

  Map<String, dynamic> toJson() {
    return {'permissions': permissions};
  }
}
