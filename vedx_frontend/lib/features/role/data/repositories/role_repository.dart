import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/role/data/models/role_full_model.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/data/requests/create_role_request.dart';
import 'package:vedx_frontend/features/role/data/requests/update_role_request.dart';
import 'package:vedx_frontend/features/role/domain/repositories/i_role_repository.dart';

class RoleRepository extends BaseRepository implements IRoleRepository {
  RoleRepository({super.client});

  @override
  Future<PaginatedResponse<RoleListModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.roles.list,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(response.data, RoleListModel.fromJson);
  }

  @override
  Future<ApiResponse> create(CreateRoleRequest request) async {
    return apiClient.post(ApiEndpoints.roles.create, data: request.toJson());
  }

  @override
  Future<RoleFullModel?> getById(String id) async {
    final response = await apiClient.get(ApiEndpoints.roles.getById(id));
    if (response.success && response.data != null) {
      return RoleFullModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> update(String id, UpdateRoleRequest request) async {
    return apiClient.patch(
      ApiEndpoints.roles.update(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> delete(String id) async {
    return apiClient.delete(ApiEndpoints.roles.delete(id));
  }
}
