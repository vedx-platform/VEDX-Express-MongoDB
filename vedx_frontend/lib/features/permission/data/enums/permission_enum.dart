import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';

/// App permission categories
enum PermissionCategory { user, membership }

/// App permissions – bit positions MUST match backend exactly
enum Permission {
  userCreate(
    bit: 1,
    label: 'Create User',
    description: 'Allows creating a new user account.',
    icon: Icons.add,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userRead(
    bit: 2,
    label: 'Read User',
    description: 'Allows viewing user profiles and details.',
    icon: Icons.visibility,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userReadPrivate(
    bit: 3,
    label: 'Read User Private Details',
    description: 'Allows viewing private user profile details.',
    icon: Icons.lock,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userUpdate(
    bit: 4,
    label: 'Update User',
    description: 'Allows updating user account details.',
    icon: Icons.edit,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userDelete(
    bit: 5,
    label: 'Delete User',
    description: 'Allows deleting user accounts.',
    icon: Icons.delete,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userBlock(
    bit: 6,
    label: 'Block User',
    description: 'Allows blocking user accounts from logging in.',
    icon: Icons.block,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  userSuspend(
    bit: 7,
    label: 'Suspend User',
    description: 'Allows temporarily suspending user accounts.',
    icon: Icons.do_disturb_on,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  userActivate(
    bit: 8,
    label: 'Activate User',
    description: 'Allows activating suspended or pending user accounts.',
    icon: Icons.check_circle,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  userRestore(
    bit: 9,
    label: 'Restore User',
    description: 'Allows restoring deleted user accounts.',
    icon: Icons.settings_backup_restore,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userPrivacyUpdate(
    bit: 10,
    label: 'Update User Privacy',
    description: 'Allows updating user privacy settings.',
    icon: Icons.lock,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.self, Scope.system],
    },
  ),
  userPermissionUpdate(
    bit: 11,
    label: 'Update User Permissions',
    description: 'Allows updating user specific permissions.',
    icon: Icons.vpn_key,
    module: VedxModule.user,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),

  organizationCreate(
    bit: 12,
    label: 'Create Organization',
    description: 'Allows creating a new organization.',
    icon: Icons.add,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  organizationRead(
    bit: 13,
    label: 'Read Organization',
    description: 'Allows viewing organization details.',
    icon: Icons.visibility,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  organizationReadPrivate(
    bit: 14,
    label: 'Read Organization Private Details',
    description: 'Allows viewing private organization details.',
    icon: Icons.lock,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  organizationUpdate(
    bit: 15,
    label: 'Update Organization',
    description: 'Allows updating organization details.',
    icon: Icons.edit,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  organizationDelete(
    bit: 16,
    label: 'Delete Organization',
    description: 'Allows deleting organizations.',
    icon: Icons.delete,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  organizationVerify(
    bit: 17,
    label: 'Verify Organization',
    description: 'Allows verifying organizations.',
    icon: Icons.verified,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  organizationSuspend(
    bit: 18,
    label: 'Suspend Organization',
    description: 'Allows suspending organizations.',
    icon: Icons.do_disturb_on,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  organizationActivate(
    bit: 19,
    label: 'Activate Organization',
    description: 'Allows activating organizations.',
    icon: Icons.check_circle,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),
  organizationFeaturesUpdate(
    bit: 20,
    label: 'Update Organization Features',
    description: 'Allows updating organization features.',
    icon: Icons.star,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  organizationPermissionUpdate(
    bit: 21,
    label: 'Update Organization Permissions',
    description: 'Allows updating organization permissions.',
    icon: Icons.vpn_key,
    module: VedxModule.organization,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),

  campusCreate(
    bit: 22,
    label: 'Create Campus',
    description: 'Allows creating a new campus.',
    icon: Icons.add,
    module: VedxModule.campus,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  campusRead(
    bit: 23,
    label: 'Read Campus',
    description: 'Allows viewing campus details.',
    icon: Icons.visibility,
    module: VedxModule.campus,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  campusReadPrivate(
    bit: 24,
    label: 'Read Campus Private Details',
    description: 'Allows viewing private campus details.',
    icon: Icons.lock,
    module: VedxModule.campus,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  campusUpdate(
    bit: 25,
    label: 'Update Campus',
    description: 'Allows updating campus details.',
    icon: Icons.edit,
    module: VedxModule.campus,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  campusDelete(
    bit: 26,
    label: 'Delete Campus',
    description: 'Allows deleting campuses.',
    icon: Icons.delete,
    module: VedxModule.campus,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),

  roleCreate(
    bit: 27,
    label: 'Create Role',
    description: 'Allows creating new security roles.',
    icon: Icons.add,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  roleRead(
    bit: 28,
    label: 'Read Role',
    description: 'Allows viewing security roles.',
    icon: Icons.visibility,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  roleReadPrivate(
    bit: 29,
    label: 'Read Role Private Details',
    description: 'Allows viewing private role details.',
    icon: Icons.lock,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  roleUpdate(
    bit: 30,
    label: 'Update Role',
    description: 'Allows updating security roles.',
    icon: Icons.edit,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  roleDelete(
    bit: 31,
    label: 'Delete Role',
    description: 'Allows deleting security roles.',
    icon: Icons.delete,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  roleUpdateSystemRole(
    bit: 32,
    label: 'Update System Role',
    description: 'Allows updating system-level roles.',
    icon: Icons.settings,
    module: VedxModule.role,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
    },
  ),

  membershipCreate(
    bit: 33,
    label: 'Create Membership',
    description: 'Allows creating organization memberships.',
    icon: Icons.add,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  membershipRead(
    bit: 34,
    label: 'Read Membership',
    description: 'Allows viewing membership details.',
    icon: Icons.visibility,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.self, Scope.campus, Scope.org],
    },
  ),
  membershipReadPrivate(
    bit: 35,
    label: 'Read Membership Private Details',
    description: 'Allows viewing private membership details.',
    icon: Icons.lock,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.self, Scope.campus, Scope.org],
    },
  ),
  membershipUpdate(
    bit: 36,
    label: 'Update Membership',
    description: 'Allows updating membership details.',
    icon: Icons.edit,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.self, Scope.campus, Scope.org],
    },
  ),
  membershipDelete(
    bit: 37,
    label: 'Delete Membership',
    description: 'Allows deleting memberships.',
    icon: Icons.delete,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  membershipStatusUpdate(
    bit: 38,
    label: 'Update Membership Status',
    description: 'Allows updating membership status.',
    icon: Icons.info,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  membershipPermissionUpdate(
    bit: 39,
    label: 'Update Membership Permissions',
    description: 'Allows updating membership specific permissions.',
    icon: Icons.vpn_key,
    module: VedxModule.membership,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org, Scope.system],
    },
  ),

  academicPeriodCreate(
    bit: 40,
    label: 'Create Academic Period',
    description: 'Allows creating a new academic period.',
    icon: Icons.add,
    module: VedxModule.academicYear,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  academicPeriodRead(
    bit: 41,
    label: 'Read Academic Period',
    description: 'Allows viewing academic periods.',
    icon: Icons.visibility,
    module: VedxModule.academicYear,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.campus, Scope.org],
    },
  ),
  academicPeriodUpdate(
    bit: 42,
    label: 'Update Academic Period',
    description: 'Allows updating academic periods.',
    icon: Icons.edit,
    module: VedxModule.academicYear,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  ),
  academicPeriodDelete(
    bit: 43,
    label: 'Delete Academic Period',
    description: 'Allows deleting academic periods.',
    icon: Icons.delete,
    module: VedxModule.academicYear,
    categoryScopes: {
      PermissionCategory.user: [Scope.system],
      PermissionCategory.membership: [Scope.org],
    },
  );

  const Permission({
    required this.bit,
    required this.label,
    required this.description,
    required this.icon,
    required this.module,
    required this.categoryScopes,
  });

  /// Bit index (compile-time safe)
  final int bit;

  /// UI label
  final String label;

  /// Detailed description of the permission
  final String description;

  /// Icon representing this permission
  final IconData icon;

  /// The functional module this permission belongs to
  final VedxModule module;

  /// Valid scopes for this permission by category
  final Map<PermissionCategory, List<Scope>> categoryScopes;

  /// Check if this permission is valid for a given category
  bool isValidForCategory(PermissionCategory category) =>
      categoryScopes.containsKey(category);

  /// Get allowed scopes for a category
  List<Scope> getScopesForCategory(PermissionCategory category) =>
      categoryScopes[category] ?? [];

  /// Runtime BigInt value (1 << bit)
  BigInt get value => BigInt.one << (bit * 3);

  /* =========================================================
     🔁 STATIC HELPERS
  ========================================================= */

  /// Convert BigInt value → list of permissions
  static List<Permission> fromValue(BigInt value) {
    return Permission.values
        .where((p) => (value >> (p.bit * 3)) & BigInt.one == BigInt.one)
        .toList();
  }

  /// Convert BigInt string → list of permissions
  static List<Permission> fromString(String value) {
    return fromValue(BigInt.tryParse(value) ?? BigInt.zero);
  }

  /// Convert list of permissions → BigInt
  static BigInt toValue(Iterable<Permission> permissions) {
    BigInt result = BigInt.zero;
    for (final p in permissions) {
      result |= (BigInt.one << (p.bit * 3));
    }
    return result;
  }

  /// Decodes a permissions bitmask string into allowed flags and scopes
  static (Map<Permission, bool> allowed, Map<Permission, Scope> scopes)
  decodeMask(String maskStr) {
    final mask = BigInt.tryParse(maskStr) ?? BigInt.zero;
    final Map<Permission, bool> allowed = {};
    final Map<Permission, Scope> scopes = {};

    for (final p in Permission.values) {
      final isAllowed = ((mask >> (p.bit * 3)) & BigInt.one) == BigInt.one;
      allowed[p] = isAllowed;

      final scopeVal = ((mask >> (p.bit * 3 + 1)) & BigInt.from(3)).toInt();
      scopes[p] = Scope.fromValue(scopeVal);
    }

    return (allowed, scopes);
  }

  /// Encodes allowed flags and scopes back into a BigInt mask string
  static String encodeMask(
    Map<Permission, bool> allowed,
    Map<Permission, Scope> scopes,
  ) {
    BigInt mask = BigInt.zero;
    for (final p in Permission.values) {
      final isAllowed = allowed[p] ?? false;
      final scope = scopes[p] ?? Scope.self;
      if (isAllowed) {
        mask |= BigInt.one << (p.bit * 3);
        mask |= BigInt.from(scope.value) << (p.bit * 3 + 1);
      }
    }
    return mask.toString();
  }
}

extension PermissionX on Permission {
  bool get allowed => Get.find<PermissionService>().has(this);
  Scope get scope => Get.find<PermissionService>().getScope(this);
}
