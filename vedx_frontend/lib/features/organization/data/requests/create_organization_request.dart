import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/organization/data/enums/delivery_mode_enum.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_type_enum.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for creating an Organization.
class CreateOrganizationRequest {
  final String name;
  final OrganizationType type;
  final DeliveryMode deliveryMode;
  final DateTime? establishedAt;
  final String? description;
  final String? tagline;
  final String? logoId;
  final List<String>? coverIds;

  const CreateOrganizationRequest({
    required this.name,
    required this.type,
    required this.deliveryMode,
    this.establishedAt,
    this.description,
    this.tagline,
    this.logoId,
    this.coverIds,
  });

  /// Safely constructs a [CreateOrganizationRequest] from flat native form values map.
  factory CreateOrganizationRequest.fromForm(Map<String, dynamic> form) {
    final nameStr = form['name'] as String? ?? '';

    final parsedType = form['type'] as OrganizationType? ?? OrganizationType.values.first;

    final parsedDelivery = form['deliveryMode'] as DeliveryMode? ?? DeliveryMode.values.first;

    final logo = FileModel.fromAny(form['logo']);
    final logoId = logo?.id;

    final coverImages = FileModel.listFrom(form['coverImages']);
    final coverIds = coverImages.isEmpty ? null : coverImages.map((e) => e.id).toList();

    return CreateOrganizationRequest(
      name: nameStr,
      type: parsedType,
      deliveryMode: parsedDelivery,
      establishedAt: form['establishedAt'] is DateTime
          ? form['establishedAt'] as DateTime
          : AppDateUtils.tryParse(form['establishedAt']?.toString()),
      description: form['description'] as String?,
      tagline: form['tagline'] as String?,
      logoId: logoId,
      coverIds: coverIds,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (name.trim().isEmpty) {
      return 'Organization name is required.';
    }
    if (establishedAt != null) {
      if (establishedAt!.isAfter(DateTime.now())) {
        return 'Established date cannot be in the future.';
      }
    }
    return null;
  }

  /// Serializes request to clean JSON for API POST request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name.trim(),
      'type': type.value,
      'deliveryMode': deliveryMode.value,
      'establishedAt': establishedAt?.toIso8601String(),
      'description': description?.trim(),
      'tagline': tagline?.trim(),
      'logoId': logoId,
      'coverIds': coverIds,
    });
  }
}

