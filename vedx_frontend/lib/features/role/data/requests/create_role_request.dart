import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for creating a Role.
class CreateRoleRequest {
  final String name;
  final MembershipRole category;
  final String? description;
  final bool? attendanceRequired;
  final List<Permission>? permissions;
  final String organizationId;
  final String campusId;

  const CreateRoleRequest({
    required this.name,
    required this.category,
    this.description,
    this.attendanceRequired,
    this.permissions,
    required this.organizationId,
    required this.campusId,
  });

  /// Safely constructs a [CreateRoleRequest] from flat native form values map.
  factory CreateRoleRequest.fromForm(Map<String, dynamic> form) {
    final name = form['name'] as String? ?? '';

    final category = form['category'] as MembershipRole? ?? MembershipRole.values.first;

    final organization = form['organization'] as OrganizationMiniModel?;
    final organizationId = organization?.id ?? form['organizationId']?.toString() ?? '';

    final campus = form['campus'];
    final campusId = (() {
      if (campus is String) return campus;
      if (campus != null && campus is Map) return campus['id']?.toString() ?? '';
      return form['campusId']?.toString() ?? '';
    })();

    final permissions = form['permissions'] as List<Permission>?;

    return CreateRoleRequest(
      name: name,
      category: category,
      description: form['description'] as String?,
      attendanceRequired: form['attendanceRequired'] as bool?,
      permissions: permissions,
      organizationId: organizationId,
      campusId: campusId,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (name.trim().isEmpty) return 'Role name is required.';
    if (organizationId.trim().isEmpty) return 'Organization is required.';
    if (campusId.trim().isEmpty) return 'Campus is required.';
    return null;
  }

  /// Serializes request to clean JSON for API POST request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name.trim(),
      'category': category.value,
      'description': description?.trim(),
      'attendanceRequired': attendanceRequired,
      'permissions': permissions != null ? Permission.toValue(permissions!).toString() : null,
      'organizationId': organizationId.trim(),
      'campusId': campusId.trim(),
    });
  }
}

