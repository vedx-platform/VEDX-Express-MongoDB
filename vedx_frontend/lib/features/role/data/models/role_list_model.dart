import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';

class RoleListModel {
  final String id;
  final String name;
  final MembershipRole category;
  final String? description;
  final bool attendanceRequired;

  const RoleListModel({
    required this.id,
    required this.name,
    required this.category,
    this.description,
    this.attendanceRequired = false,
  });

  factory RoleListModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return RoleListModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      category: MembershipRole.fromValue(JsonUtils.getString(m, 'category')),
      description: JsonUtils.getString(m, 'description'),
      attendanceRequired: JsonUtils.getBool(m, 'attendanceRequired'),
    );
  }

  factory RoleListModel.mock() {
    return RoleListModel(
      id: "0",
      name: "Loading...",
      category: MembershipRole.student,
      attendanceRequired: false,
    );
  }
}
