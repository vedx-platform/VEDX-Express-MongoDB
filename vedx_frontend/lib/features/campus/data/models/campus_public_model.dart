import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/models/address_model.dart';

import 'package:vedx_frontend/features/campus/data/enums/campus_status.dart';

class CampusPublicModel {
  final String id;
  final String name;
  final String code;
  final CampusStatus status;
  final bool isPrimary;
  final String? logoUrl;
  final OrganizationMiniModel? organization;
  final DateTime? establishedAt;
  final List<String> facilities;
  final AddressModel? address;
  final DateTime? createdAt;

  const CampusPublicModel({
    required this.id,
    required this.name,
    required this.code,
    required this.status,
    required this.isPrimary,
    this.logoUrl,
    this.organization,
    this.establishedAt,
    this.facilities = const [],
    this.address,
    this.createdAt,
  });

  factory CampusPublicModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return CampusPublicModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      status: CampusStatus.fromValue(JsonUtils.getString(m, 'status')),
      isPrimary: JsonUtils.getBool(m, 'isPrimary'),
      logoUrl: JsonUtils.getString(m, 'logoUrl'),
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      establishedAt: JsonUtils.getDateTime(m, 'establishedAt'),
      facilities: JsonUtils.getStringList(m, 'facilities') ?? [],
      address: m['address'] != null
          ? AddressModel.fromJson(m['address'])
          : null,
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
    );
  }
}
