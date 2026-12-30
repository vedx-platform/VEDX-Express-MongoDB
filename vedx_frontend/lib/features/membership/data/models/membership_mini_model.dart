import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';

class MembershipMiniModel {
  final String id;
  final String name;
  final String code;
  final MembershipStatus status;
  final String? avatarUrl;

  const MembershipMiniModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    this.avatarUrl,
  });

  factory MembershipMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return MembershipMiniModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      status: MembershipStatus.fromValue(JsonUtils.getString(m, 'status')),
      avatarUrl: JsonUtils.getString(m, 'avatarUrl'),
    );
  }

  factory MembershipMiniModel.mock() {
    return MembershipMiniModel(
      id: "0",
      name: "Loading...",
      code: "LOADING",
      status: MembershipStatus.active,
      avatarUrl: null,
    );
  }
}
