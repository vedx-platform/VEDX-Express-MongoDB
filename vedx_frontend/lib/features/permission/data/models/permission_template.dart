import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/features/user/data/enums/user_role.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';

// ---------------------------------------------------------------------------
// Role → Category → Permission → Scope
// Mirrors backend: src/common/permissions/permissions.template.js
// ---------------------------------------------------------------------------
const Map<Object, Map<PermissionCategory, Map<Permission, Scope>>>
rolePermissionTemplates = {
  // ── Platform roles ──────────────────────────────────────────────────────
  UserRole.superAdmin: {
    PermissionCategory.user: {
      Permission.userCreate: Scope.system,
      Permission.userRead: Scope.system,
      Permission.userReadPrivate: Scope.system,
      Permission.userUpdate: Scope.system,
      Permission.userDelete: Scope.system,
      Permission.userBlock: Scope.system,
      Permission.userSuspend: Scope.system,
      Permission.userActivate: Scope.system,
      Permission.userRestore: Scope.system,
      Permission.userPermissionUpdate: Scope.system,
      Permission.organizationCreate: Scope.system,
      Permission.organizationRead: Scope.system,
      Permission.organizationReadPrivate: Scope.system,
      Permission.organizationUpdate: Scope.system,
      Permission.organizationDelete: Scope.system,
      Permission.organizationVerify: Scope.system,
      Permission.organizationSuspend: Scope.system,
      Permission.organizationActivate: Scope.system,
      Permission.organizationFeaturesUpdate: Scope.system,
      Permission.organizationPermissionUpdate: Scope.system,
      Permission.campusCreate: Scope.system,
      Permission.campusRead: Scope.system,
      Permission.campusReadPrivate: Scope.system,
      Permission.campusUpdate: Scope.system,
      Permission.campusDelete: Scope.system,
      Permission.roleCreate: Scope.system,
      Permission.roleRead: Scope.system,
      Permission.roleReadPrivate: Scope.system,
      Permission.roleUpdate: Scope.system,
      Permission.roleDelete: Scope.system,
      Permission.roleUpdateSystemRole: Scope.system,
      Permission.membershipCreate: Scope.system,
      Permission.membershipRead: Scope.system,
      Permission.membershipReadPrivate: Scope.system,
      Permission.membershipUpdate: Scope.system,
      Permission.membershipDelete: Scope.system,
      Permission.membershipStatusUpdate: Scope.system,
      Permission.membershipPermissionUpdate: Scope.system,
    },
  },

  UserRole.vedxEmployee: {
    PermissionCategory.user: {
      Permission.userRead: Scope.system,
      Permission.userReadPrivate: Scope.system,
      Permission.userUpdate: Scope.system,
      Permission.organizationRead: Scope.system,
      Permission.organizationReadPrivate: Scope.system,
      Permission.campusRead: Scope.system,
      Permission.campusReadPrivate: Scope.system,
      Permission.roleRead: Scope.system,
      Permission.roleReadPrivate: Scope.system,
      Permission.membershipRead: Scope.system,
      Permission.membershipReadPrivate: Scope.system,
    },
  },

  UserRole.vedxUser: {
    PermissionCategory.user: {
      Permission.userRead: Scope.self,
      Permission.userReadPrivate: Scope.self,
      Permission.userUpdate: Scope.self,
    },
  },

  // ── Membership (org/campus) roles ────────────────────────────────────────────
  MembershipRole.organizationAdmin: {
    PermissionCategory.membership: {
      Permission.organizationRead: Scope.org,
      Permission.organizationReadPrivate: Scope.org,
      Permission.organizationUpdate: Scope.org,
      Permission.organizationFeaturesUpdate: Scope.org,
      Permission.organizationPermissionUpdate: Scope.org,
      Permission.campusCreate: Scope.org,
      Permission.campusRead: Scope.org,
      Permission.campusReadPrivate: Scope.org,
      Permission.campusUpdate: Scope.org,
      Permission.campusDelete: Scope.org,
      Permission.roleCreate: Scope.org,
      Permission.roleRead: Scope.org,
      Permission.roleReadPrivate: Scope.org,
      Permission.roleUpdate: Scope.org,
      Permission.roleDelete: Scope.org,
      Permission.membershipCreate: Scope.org,
      Permission.membershipRead: Scope.org,
      Permission.membershipReadPrivate: Scope.org,
      Permission.membershipUpdate: Scope.org,
      Permission.membershipDelete: Scope.org,
      Permission.membershipStatusUpdate: Scope.org,
      Permission.membershipPermissionUpdate: Scope.org,
    },
  },

  MembershipRole.campusAdmin: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.campusReadPrivate: Scope.campus,
      Permission.campusUpdate: Scope.campus,
      Permission.membershipCreate: Scope.campus,
      Permission.membershipRead: Scope.campus,
      Permission.membershipReadPrivate: Scope.campus,
      Permission.membershipUpdate: Scope.campus,
      Permission.membershipDelete: Scope.campus,
      Permission.membershipStatusUpdate: Scope.campus,
      Permission.membershipPermissionUpdate: Scope.campus,
    },
  },

  MembershipRole.principal: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.campusReadPrivate: Scope.campus,
      Permission.campusUpdate: Scope.campus,
      Permission.membershipCreate: Scope.campus,
      Permission.membershipRead: Scope.campus,
      Permission.membershipReadPrivate: Scope.campus,
      Permission.membershipUpdate: Scope.campus,
      Permission.membershipDelete: Scope.campus,
      Permission.membershipStatusUpdate: Scope.campus,
      Permission.membershipPermissionUpdate: Scope.campus,
    },
  },

  MembershipRole.teacher: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.campus,
      Permission.membershipReadPrivate: Scope.self,
      Permission.membershipUpdate: Scope.self,
    },
  },

  MembershipRole.driver: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.self,
      Permission.membershipReadPrivate: Scope.self,
      Permission.membershipUpdate: Scope.self,
    },
  },

  MembershipRole.accountant: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.campus,
      Permission.membershipReadPrivate: Scope.campus,
      Permission.membershipUpdate: Scope.self,
    },
  },

  MembershipRole.librarian: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.campus,
      Permission.membershipReadPrivate: Scope.self,
      Permission.membershipUpdate: Scope.self,
    },
  },

  MembershipRole.staff: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.self,
      Permission.membershipReadPrivate: Scope.self,
      Permission.membershipUpdate: Scope.self,
    },
  },

  MembershipRole.student: {
    PermissionCategory.membership: {
      Permission.campusRead: Scope.campus,
      Permission.membershipRead: Scope.self,
      Permission.membershipReadPrivate: Scope.self,
      Permission.membershipUpdate: Scope.self,
    },
  },
};

// ---------------------------------------------------------------------------
// Encodes a template entry into a BigInt permission mask string.
// Mirrors backend: getTemplatePermissionsForCategory()
// ---------------------------------------------------------------------------

/// Returns a BigInt mask string for the given [role] and [category].
///
/// Returns `"0"` if no template is defined for the combination.
String getTemplatePermissionsForCategory(
  Object role,
  PermissionCategory category,
) {
  final template = rolePermissionTemplates[role]?[category];
  if (template == null) return '0';

  BigInt mask = BigInt.zero;
  for (final entry in template.entries) {
    final Permission perm = entry.key;
    final Scope scope = entry.value;

    // Each permission occupies 3 bits at offset (bit * 3):
    //   bit 0 → allowed flag
    //   bits 1-2 → scope value
    final int offset = perm.bit * 3;
    mask |= BigInt.one << offset; // allowed = 1
    mask |= BigInt.from(scope.value) << (offset + 1); // scope bits
  }

  return mask.toString();
}
