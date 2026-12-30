import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/role/data/models/role_mini_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class MyActiveMembershipModel {
  final String id;
  final String name;
  final String code;
  final String? avatarUrl;
  final MembershipStatus status;
  final DateTime? joinedAt;
  final OrganizationMiniModel organization;
  final RoleMiniModel role;
  final CampusMiniModel campus;

  const MyActiveMembershipModel({
    required this.id,
    required this.name,
    required this.code,
    this.avatarUrl,
    required this.status,
    this.joinedAt,
    required this.organization,
    required this.role,
    required this.campus,
  });

  factory MyActiveMembershipModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return MyActiveMembershipModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      avatarUrl: JsonUtils.getString(m, 'avatarUrl'),
      status: MembershipStatus.fromValue(JsonUtils.getString(m, 'status')),
      joinedAt: JsonUtils.getDateTime(m, 'joinedAt'),
      organization: OrganizationMiniModel.fromJson(m['organization']),
      role: RoleMiniModel.fromJson(m['role']),
      campus: CampusMiniModel.fromJson(m['campus']),
    );
  }
}
