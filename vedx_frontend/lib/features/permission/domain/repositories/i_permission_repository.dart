import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/features/permission/data/requests/set_permissions_request.dart';

abstract class IPermissionRepository {
  Future<ApiResponse> getGlobalPermissions(String userId);
  Future<ApiResponse> setGlobalPermissions(
    String userId,
    SetPermissionsRequest request,
  );
  Future<ApiResponse> getOrganizationPermissions(
    String userId,
    String organizationId,
  );
  Future<ApiResponse> setOrganizationPermissions(
    String userId,
    String organizationId,
    SetPermissionsRequest request,
  );
  Future<ApiResponse> removeOrganizationPermissions(
    String userId,
    String organizationId,
  );
  Future<ApiResponse> getMembershipPermissions(String membershipId);
  Future<ApiResponse> setMembershipPermissions(
    String membershipId,
    SetPermissionsRequest request,
  );
  Future<ApiResponse> removeMembershipPermissions(String membershipId);
  Future<ApiResponse> getPermissionProfile(String userId);
}
