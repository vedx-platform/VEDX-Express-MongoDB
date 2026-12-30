import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class RoleFullModel {
  final String id;
  final OrganizationMiniModel? organization;
  final String name;
  final MembershipRole category;
  final String? description;
  final bool attendanceRequired;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final String? permissions;
  final MembershipMiniModel? createdBy;
  final MembershipMiniModel? updatedBy;
  final bool fullProfile;

  const RoleFullModel({
    required this.id,
    this.organization,
    required this.name,
    required this.category,
    this.description,
    this.attendanceRequired = false,
    this.createdAt,
    this.updatedAt,
    this.permissions,
    this.createdBy,
    this.updatedBy,
    this.fullProfile = false,
  });

  factory RoleFullModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return RoleFullModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      name: JsonUtils.getString(m, 'name') ?? '',
      category: MembershipRole.fromValue(JsonUtils.getString(m, 'category')),
      description: JsonUtils.getString(m, 'description'),
      permissions: JsonUtils.getString(m, 'permissions'),
      attendanceRequired: JsonUtils.getBool(m, 'attendanceRequired'),
      createdBy: m['createdBy'] != null
          ? MembershipMiniModel.fromJson(m['createdBy'])
          : null,
      updatedBy: m['updatedBy'] != null
          ? MembershipMiniModel.fromJson(m['updatedBy'])
          : null,
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
      fullProfile: JsonUtils.getBool(m, 'fullProfile'),
    );
  }

  /// Converts a model instance into a map for populating initial values in the form.
  Map<String, dynamic> toFormMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'description': description,
      'attendanceRequired': attendanceRequired,
      'permissions': Permission.fromString(permissions ?? "0"),
      'organization': organization,
    };
  }
}
