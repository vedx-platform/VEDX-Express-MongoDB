import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';

class CampusListModel {
  final String id;
  final String name;
  final String code;
  final CampusStatus status;
  final bool isPrimary;
  final String? logoUrl;
  final String? city;
  final String? state;

  const CampusListModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    this.isPrimary = false,
    this.logoUrl,
    this.city,
    this.state,
  });

  factory CampusListModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    final addressMap = JsonUtils.toMap(m['address']);

    return CampusListModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      status: CampusStatus.fromValue(JsonUtils.getString(m, 'status')),
      isPrimary: JsonUtils.getBool(m, 'isPrimary'),
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
      city: JsonUtils.getString(addressMap, 'city'),
      state: JsonUtils.getString(addressMap, 'state'),
    );
  }

  factory CampusListModel.mock() {
    return CampusListModel(
      id: "0",
      name: "Loading...",
      code: "LOADING",
      status: CampusStatus.active,
      isPrimary: false,
    );
  }
}
