/// Single Source of Truth for all Backend API Endpoints in VEDX.
abstract class ApiEndpoints {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: "http://10.26.5.186:5000/api",
  );

  static const auth = _AuthEndpoints();
  static const otp = _OtpEndpoints();
  static const users = _UserEndpoints();
  static const organizations = _OrganizationEndpoints();
  static const campuses = _CampusEndpoints();
  static const files = _FileEndpoints();
  static const roles = _RoleEndpoints();
  static const memberships = _MembershipEndpoints();
  static const sessions = _SessionEndpoints();
  static const permissions = _PermissionEndpoints();
  static const academicPeriods = _AcademicPeriodEndpoints();
}

class _AuthEndpoints {
  const _AuthEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/auth";

  // Registration Flow
  String get completeRegistration => '$root/register/complete';

  // Login Flow
  String get getLoginAccounts => '$root/login/accounts';
  String get loginWithPassword => '$root/login/password';

  // Membership Selection
  String get switchMembership => '$root/membership/switch';

  // Password Management
  String get changePassword => '$root/password/change';
  String get resetPassword => '$root/password/reset';

  // Status & Me
  String get getStatus => '$root/status';
  String get getMe => '$root/me';
}

class _UserEndpoints {
  const _UserEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/users";

  String get listMini => '$root/mini';
  String getMiniById(String id) => '$listMini/$id';
  String getMiniByIds(List<String> ids) => '$listMini/${ids.join(",")}';
  String get list => '$root/';
  String getById(String id) => '$root/$id';
  String update(String id) => '$root/$id';
  String updatePrivacy(String id) => '$root/$id/privacy';

  String deleteUser(String id) => '$root/$id';
  String restore(String id) => '$root/$id/restore';
  String block(String id) => '$root/$id/block';
  String unblock(String id) => '$root/$id/unblock';
  String suspend(String id) => '$root/$id/suspend';
  String activate(String id) => '$root/$id/activate';

  String changeEmail(String id) => '$root/$id/email/change';
  String changePhone(String id) => '$root/$id/phone/change';
  String changeAadhaar(String id) => '$root/$id/aadhaar/change';
}

class _OrganizationEndpoints {
  const _OrganizationEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/organizations";

  String get listMini => '$root/mini';
  String getMiniById(String id) => '$listMini/$id';
  String getMiniByIds(List<String> ids) => '$listMini/${ids.join(",")}';
  String get list => '$root/';
  String get create => '$root/';
  String getById(String id) => '$root/$id';
  String getCurrentAcademicYear(String id) => '$root/$id/academic-year';
  String update(String id) => '$root/$id';
  String updateAcademicConfig(String id) => '$root/$id/academic';
  String verify(String id) => '$root/$id/verify';
  String suspend(String id) => '$root/$id/suspend';
  String activate(String id) => '$root/$id/activate';
  String delete(String id) => '$root/$id';
}

class _CampusEndpoints {
  const _CampusEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/campuses";

  String get listMini => '$root/mini';
  String getMiniById(String id) => '$listMini/$id';
  String getMiniByIds(List<String> ids) => '$listMini/${ids.join(",")}';
  String get list => '$root/';
  String get create => '$root/';
  String getById(String id) => '$root/$id';
  String getStatus(String id) => '$root/$id/status';
  String update(String id) => '$root/$id';
  String updateSchedule(String id) => '$root/$id/schedule';
  String updateFacilities(String id) => '$root/$id/facilities';
  String setPrimary(String id) => '$root/$id/set-primary';
  String delete(String id) => '$root/$id';
}

class _RoleEndpoints {
  const _RoleEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/roles";

  String get list => '$root/';
  String get create => '$root/';
  String getById(String id) => '$root/$id';
  String update(String id) => '$root/$id';
  String delete(String id) => '$root/$id';
}

class _MembershipEndpoints {
  const _MembershipEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/memberships";

  String get getStats => '$root/stats';
  String get list => '$root/';
  String get mini => '$root/mini';
  String getMiniById(String id) => '$mini/$id';
  String getMiniByIds(List<String> ids) => '$mini/${ids.join(",")}';

  String get listPendingInvitations => '$root/me/invitations';
  String acceptInvitation(String id) => '$root/me/invitations/$id/accept';
  String rejectInvitation(String id) => '$root/me/invitations/$id/reject';
  String get getMyActiveMemberships => '$root/me/active';

  String get create => '$root/';
  String getById(String id) => '$root/$id';
  String update(String id) => '$root/$id';
  String activate(String id) => '$root/$id/activate';
  String reject(String id) => '$root/$id/reject';
  String suspend(String id) => '$root/$id/suspend';
  String revoke(String id) => '$root/$id/revoke';
  String delete(String id) => '$root/$id';
}

class _FileEndpoints {
  const _FileEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/files";

  // Upload Sessions
  String get uploadSessions => "$root/upload-sessions";
  String get uploadSessionsBulk => "$root/upload-sessions/bulk";
  String uploadPart(String sessionId, int partNumber) =>
      "$root/upload-sessions/$sessionId/parts/$partNumber";
  String completeUploadSession(String sessionId) =>
      "$root/upload-sessions/$sessionId/complete";
  String get completeUploadSessionsBulk =>
      "$root/upload-sessions/bulk/complete";
  String abortUploadSession(String sessionId) =>
      "$root/upload-sessions/$sessionId/abort";

  // Public Assets
  String publicAsset(String fileId, [String? variant]) =>
      variant != null ? "$root/public/$fileId/$variant" : "$root/public/$fileId";

  // Resource Links
  String links(String fileId) => "$root/$fileId/links";
  String unlink(String fileId, String linkId) => "$root/$fileId/links/$linkId";
  String resourceFiles(String resourceType, String resourceId) =>
      "$root/resources/$resourceType/$resourceId";

  // Access & Previews
  String url(String fileId) => "$root/$fileId/url";
  String view(String fileId) => "$root/$fileId/view";
  String preview(String fileId) => "$root/$fileId/preview";
  String download(String fileId) => "$root/$fileId/download";
  String metadata(String fileId) => "$root/$fileId";
  String owner(String ownerType, String ownerId) =>
      "$root/owner/$ownerType/$ownerId";
  String delete(String fileId) => "$root/$fileId";

  String get deleteBulk => "$root/bulk";
  String get stats => "$root/stats";
}

class _SessionEndpoints {
  const _SessionEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/sessions";

  String get logout => '$root/logout';
  String get logoutAll => '$root/logout/all';
  String get getActiveSessions => '$root/';
  String revokeSession(String sessionId) => '$root/$sessionId';
}

class _PermissionEndpoints {
  const _PermissionEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/permissions";

  String global(String userId) => "$root/$userId/global";
  String organization(String userId, String organizationId) =>
      "$root/$userId/organizations/$organizationId";
  String membership(String membershipId) => "$root/memberships/$membershipId";
  String profile(String userId) => "$root/$userId";
}

class _AcademicPeriodEndpoints {
  const _AcademicPeriodEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/academic-periods";

  String get create => '$root/';
  String get list => '$root/';
  String get listMini => '$root/mini';
  String getById(String id) => '$root/$id';
  String update(String id) => '$root/$id';
  String updateStatus(String id) => '$root/$id/status';
  String delete(String id) => '$root/$id';
}

class _OtpEndpoints {
  const _OtpEndpoints();
  String get root => "${ApiEndpoints.baseUrl}/otp";

  String get send => '$root/send';
  String get resend => '$root/resend';
  String get verify => '$root/verify';
}
