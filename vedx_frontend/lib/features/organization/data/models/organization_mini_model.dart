import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class OrganizationMiniModel {
  final String id;
  final String name;
  final String code;
  final String? logoUrl;
  final OrganizationStatus status;
  final bool verified;

  const OrganizationMiniModel({
    required this.id,
    required this.name,
    required this.code,
    this.logoUrl,
    required this.status,
    this.verified = false,
  });

  factory OrganizationMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return OrganizationMiniModel(
      id: JsonUtils.extractId(m["_id"] ?? m["id"]) ?? "",
      name: JsonUtils.getString(m, "name") ?? "",
      code: JsonUtils.getString(m, "code") ?? "",
      logoUrl: JsonUtils.getString(m, "logoUrl"),
      status: OrganizationStatus.fromValue(m["status"]),
      verified: m["verified"] ?? false,
    );
  }

  factory OrganizationMiniModel.mock() {
    return OrganizationMiniModel(
      id: "0",
      name: "Loading...",
      code: "LOADING",
      logoUrl: "",
      status: OrganizationStatus.active,
      verified: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OrganizationMiniModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}
