import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/permission/data/requests/set_permissions_request.dart';
import 'package:vedx_frontend/features/permission/domain/repositories/i_permission_repository.dart';

class PermissionRepository extends BaseRepository
    implements IPermissionRepository {
  PermissionRepository({super.client});

  // ─── Global (User) Permissions ─────────────────────────────────────────────
  @override
  Future<ApiResponse> getGlobalPermissions(String userId) async {
    return apiClient.get(ApiEndpoints.permissions.global(userId));
  }

  @override
  Future<ApiResponse> setGlobalPermissions(
    String userId,
    SetPermissionsRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.permissions.global(userId),
      data: request.toJson(),
    );
  }

  // ─── Organization Permissions ──────────────────────────────────────────────
  @override
  Future<ApiResponse> getOrganizationPermissions(
    String userId,
    String organizationId,
  ) async {
    return apiClient.get(
      ApiEndpoints.permissions.organization(userId, organizationId),
    );
  }

  @override
  Future<ApiResponse> setOrganizationPermissions(
    String userId,
    String organizationId,
    SetPermissionsRequest request,
  ) async {
    return apiClient.put(
      ApiEndpoints.permissions.organization(userId, organizationId),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> removeOrganizationPermissions(
    String userId,
    String organizationId,
  ) async {
    return apiClient.delete(
      ApiEndpoints.permissions.organization(userId, organizationId),
    );
  }

  // ─── Membership Permissions ────────────────────────────────────────────────────
  @override
  Future<ApiResponse> getMembershipPermissions(String membershipId) async {
    return apiClient.get(ApiEndpoints.permissions.membership(membershipId));
  }

  @override
  Future<ApiResponse> setMembershipPermissions(
    String membershipId,
    SetPermissionsRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.permissions.membership(membershipId),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> removeMembershipPermissions(String membershipId) async {
    return apiClient.delete(ApiEndpoints.permissions.membership(membershipId));
  }

  // ─── Permission Profile ──────────────────────────────────────────────────────
  @override
  Future<ApiResponse> getPermissionProfile(String userId) async {
    return apiClient.get(ApiEndpoints.permissions.profile(userId));
  }
}
