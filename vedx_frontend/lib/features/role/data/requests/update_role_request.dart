import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for updating an existing Role (partial patch).
class UpdateRoleRequest {
  final String? name;
  final MembershipRole? category;
  final String? description;
  final bool? attendanceRequired;
  final List<Permission>? permissions;
  final String? organizationId;
  final bool? updateExistingMemberships;

  const UpdateRoleRequest({
    this.name,
    this.category,
    this.description,
    this.attendanceRequired,
    this.permissions,
    this.organizationId,
    this.updateExistingMemberships,
  });

  /// Safely constructs an [UpdateRoleRequest] from flat native form values map.
  factory UpdateRoleRequest.fromForm(Map<String, dynamic> form) {
    final name = form['name'] as String?;

    final category = form['category'] as MembershipRole?;

    final organization = form['organization'] as OrganizationMiniModel?;
    final organizationId = organization?.id;

    final permissions = form['permissions'] as List<Permission>?;

    return UpdateRoleRequest(
      name: name,
      category: category,
      description: form['description'] as String?,
      attendanceRequired: form['attendanceRequired'] as bool?,
      permissions: permissions,
      organizationId: organizationId,
      updateExistingMemberships: form['updateExistingMemberships'] as bool?,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (name != null && name!.trim().isEmpty) {
      return 'Role name cannot be empty.';
    }
    return null;
  }

  /// Serializes request to clean JSON for API PATCH request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'name': name?.trim(),
      'category': category?.value,
      'description': description?.trim(),
      'attendanceRequired': attendanceRequired,
      'permissions': permissions != null ? Permission.toValue(permissions!).toString() : null,
      'updateExistingMemberships': updateExistingMemberships,
    });
  }
}

