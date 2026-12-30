/// Strongly typed enum for SessionStatus matching backend SessionStatus enum.
enum SessionStatus {
  active('ACTIVE'),
  expired('EXPIRED'),
  revoked('REVOKED'),
  userBlocked('USER_BLOCKED'),
  userSuspended('USER_SUSPENDED'),
  userDeleted('USER_DELETED'),
  orgBlocked('ORG_BLOCKED'),
  orgSuspended('ORG_SUSPENDED'),
  campusBlocked('CAMPUS_BLOCKED'),
  campusSuspended('CAMPUS_SUSPENDED'),
  membershipBlocked('MEMBERSHIP_BLOCKED'),
  membershipSuspended('MEMBERSHIP_SUSPENDED'),
  membershipRevoked('MEMBERSHIP_REVOKED');

  final String value;
  const SessionStatus(this.value);

  static SessionStatus fromString(String? val) {
    if (val == null) return SessionStatus.active;
    return SessionStatus.values.firstWhere(
      (e) => e.value.toUpperCase() == val.toUpperCase(),
      orElse: () => SessionStatus.active,
    );
  }

  bool get isActive => this == SessionStatus.active;
}
