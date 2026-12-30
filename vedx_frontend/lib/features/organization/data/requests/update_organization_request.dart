import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/organization/data/enums/delivery_mode_enum.dart';
import 'package:vedx_frontend/features/organization/data/enums/organization_type_enum.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for updating an existing Organization (partial patch).
class UpdateOrganizationRequest {
  final String? name;
  final OrganizationType? type;
  final DeliveryMode? deliveryMode;
  final DateTime? establishedAt;
  final String? description;
  final String? tagline;
  final String? logoId;
  final List<String>? coverIds;

  const UpdateOrganizationRequest({
    this.name,
    this.type,
    this.deliveryMode,
    this.establishedAt,
    this.description,
    this.tagline,
    this.logoId,
    this.coverIds,
  });

  /// Safely constructs an [UpdateOrganizationRequest] from flat native form values map.
  factory UpdateOrganizationRequest.fromForm(Map<String, dynamic> form) {
    final nameStr = form['name'] as String?;

    final typeVal = form['type'] as OrganizationType?;

    final deliveryVal = form['deliveryMode'] as DeliveryMode?;

    final logo = FileModel.fromAny(form['logo']);
    final logoId = logo?.id;

    final coverImages = FileModel.listFrom(form['coverImages']);
    final coverIds = coverImages.isEmpty ? null : coverImages.map((e) => e.id).toList();

    return UpdateOrganizationRequest(
      name: nameStr,
      type: typeVal,
      deliveryMode: deliveryVal,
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
    if (name != null && name!.trim().isEmpty) {
      return 'Organization name cannot be empty.';
    }
    if (establishedAt != null) {
      if (establishedAt!.isAfter(DateTime.now())) {
        return 'Established date cannot be in the future.';
      }
    }
    return null;
  }

  /// Serializes request to clean JSON for API PATCH request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name?.trim(),
      'type': type?.value,
      'deliveryMode': deliveryMode?.value,
      'establishedAt': establishedAt?.toIso8601String(),
      'description': description?.trim(),
      'tagline': tagline?.trim(),
      'logoId': logoId,
      'coverIds': coverIds,
    });
  }
}

