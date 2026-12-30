import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/role/data/models/role_mini_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';

class MembershipListModel {
  final String id;
  final String userId;
  final String name;
  final String code;
  final Gender? gender;
  final MembershipStatus status;
  final bool attendanceRequired;
  final RoleMiniModel? role;
  final CampusMiniModel? campus;
  final OrganizationMiniModel? organization;
  final DateTime? dob;
  final DateTime? joinedAt;
  final DateTime? createdAt;
  final String? avatarUrl;

  MembershipListModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.code,
    this.gender,
    required this.status,
    this.attendanceRequired = false,
    this.role,
    this.campus,
    this.organization,
    this.dob,
    this.joinedAt,
    this.createdAt,
    this.avatarUrl,
  });

  factory MembershipListModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return MembershipListModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      userId: JsonUtils.extractId(m['userId']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      gender: Gender.fromValue(JsonUtils.getString(m, 'gender')),
      status: MembershipStatus.fromValue(JsonUtils.getString(m, 'status')),
      attendanceRequired: JsonUtils.getBool(m, 'attendanceRequired'),
      role: m['role'] != null ? RoleMiniModel.fromJson(m['role']) : null,
      campus: m['campus'] != null
          ? CampusMiniModel.fromJson(m['campus'])
          : null,
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      dob: JsonUtils.getDateTime(m, 'dob'),
      joinedAt: JsonUtils.getDateTime(m, 'joinedAt'),
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      avatarUrl: JsonUtils.getString(m, 'avatarUrl'),
    );
  }
}
