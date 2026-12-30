import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';

class RoleMiniModel {
  final String id;
  final String name;
  final MembershipRole category;

  const RoleMiniModel({
    required this.id,
    required this.name,
    required this.category,
  });

  factory RoleMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return RoleMiniModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      category: MembershipRole.fromValue(JsonUtils.getString(m, 'category')),
    );
  }

  factory RoleMiniModel.mock() {
    return RoleMiniModel(
      id: "0",
      name: "Loading...",
      category: MembershipRole.student,
    );
  }
}
