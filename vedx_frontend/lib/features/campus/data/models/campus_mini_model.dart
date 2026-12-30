import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';

class CampusMiniModel {
  final String id;
  final String name;
  final String code;
  final CampusStatus status;
  final String? logoUrl;

  const CampusMiniModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    this.logoUrl,
  });

  factory CampusMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return CampusMiniModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      status: CampusStatus.fromValue(JsonUtils.getString(m, 'status')),
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
    );
  }

  factory CampusMiniModel.mock() {
    return CampusMiniModel(
      id: "0",
      name: "Loading...",
      code: "LOADING",
      status: CampusStatus.active,
      logoUrl: null,
    );
  }
}
