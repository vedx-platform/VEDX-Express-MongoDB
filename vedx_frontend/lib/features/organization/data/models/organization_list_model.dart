import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_status.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_type_enum.dart';
import 'package:vedx_frontend/features/organization/data/enums/delivery_mode_enum.dart';

class OrganizationListModel {
  final String id;
  final String name;
  final String code;
  final String? logoUrl;
  final OrganizationStatus status;
  final OrganizationType type;
  final DeliveryMode deliveryMode;
  final bool verified;
  final DateTime? establishedAt;
  final DateTime? createdAt;

  OrganizationListModel({
    required this.id,
    required this.name,
    required this.code,
    this.logoUrl,
    required this.status,
    required this.type,
    this.deliveryMode = DeliveryMode.onsite,
    this.verified = false,
    this.establishedAt,
    this.createdAt,
  });

  factory OrganizationListModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return OrganizationListModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
      status: OrganizationStatus.fromValue(m['status']),
      type: OrganizationType.fromValue(m['type']),
      deliveryMode: DeliveryMode.fromValue(m['deliveryMode']),
      verified: m['verified'] ?? false,
      establishedAt: JsonUtils.getDateTime(m, 'establishedAt'),
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
    );
  }
}
