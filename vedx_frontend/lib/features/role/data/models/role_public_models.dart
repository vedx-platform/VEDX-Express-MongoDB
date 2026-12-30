import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';

class RolePublicModel {
  final String id;
  final OrganizationMiniModel? organization;
  final String name;
  final MembershipRole category;
  final String? description;
  final bool attendanceRequired;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RolePublicModel({
    required this.id,
    this.organization,
    required this.name,
    required this.category,
    this.description,
    this.attendanceRequired = false,
    this.createdAt,
    this.updatedAt,
  });

  factory RolePublicModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return RolePublicModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      name: JsonUtils.getString(m, 'name') ?? '',
      category: MembershipRole.fromValue(JsonUtils.getString(m, 'category')),
      description: JsonUtils.getString(m, 'description'),
      attendanceRequired: JsonUtils.getBool(m, 'attendanceRequired'),
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
    );
  }
}
