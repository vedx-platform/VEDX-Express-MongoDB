import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/role/data/models/role_mini_model.dart';

class PermissionProfileOrganizationPermission {
  final OrganizationMiniModel organization;
  final String permissions;

  const PermissionProfileOrganizationPermission({
    required this.organization,
    required this.permissions,
  });

  factory PermissionProfileOrganizationPermission.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return PermissionProfileOrganizationPermission(
      organization: OrganizationMiniModel.fromJson(m['organization']),
      permissions: JsonUtils.getString(m, 'permissions') ?? '0',
    );
  }
}

class PermissionProfileMembership {
  final MembershipMiniModel membership;
  final OrganizationMiniModel organization;
  final CampusMiniModel campus;
  final RoleMiniModel? role;
  final String permissions;
  final String computed;

  const PermissionProfileMembership({
    required this.membership,
    required this.organization,
    required this.campus,
    this.role,
    required this.permissions,
    required this.computed,
  });

  factory PermissionProfileMembership.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return PermissionProfileMembership(
      membership: MembershipMiniModel.fromJson(m['membership']),
      organization: OrganizationMiniModel.fromJson(m['organization']),
      campus: CampusMiniModel.fromJson(m['campus']),
      role: m['role'] != null ? RoleMiniModel.fromJson(m['role']) : null,
      permissions: JsonUtils.getString(m, 'permissions') ?? '0',
      computed: JsonUtils.getString(m, 'computed') ?? '0',
    );
  }
}

class PermissionProfileModel {
  final String id;
  final UserMiniModel user;
  final String global;
  final List<PermissionProfileOrganizationPermission> organizationPermissions;
  final List<PermissionProfileMembership> memberships;
  final DateTime? updatedAt;

  const PermissionProfileModel({
    required this.id,
    required this.user,
    required this.global,
    required this.organizationPermissions,
    required this.memberships,
    this.updatedAt,
  });

  factory PermissionProfileModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    final organizationPermissionsJson = m['organizationPermissions'] as List? ?? [];
    final organizationPermissions = organizationPermissionsJson
        .map((e) => PermissionProfileOrganizationPermission.fromJson(e))
        .toList();

    final membershipsJson = m['memberships'] as List? ?? [];
    final memberships = membershipsJson
        .map((e) => PermissionProfileMembership.fromJson(e))
        .toList();

    return PermissionProfileModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      user: UserMiniModel.fromJson(m['user']),
      global: JsonUtils.getString(m, 'global') ?? '0',
      organizationPermissions: organizationPermissions,
      memberships: memberships,
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
    );
  }
}
