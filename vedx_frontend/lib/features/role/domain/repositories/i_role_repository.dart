import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/role/data/models/role_full_model.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/data/requests/create_role_request.dart';
import 'package:vedx_frontend/features/role/data/requests/update_role_request.dart';

abstract class IRoleRepository {
  Future<PaginatedResponse<RoleListModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<ApiResponse> create(CreateRoleRequest request);
  Future<RoleFullModel?> getById(String id);
  Future<ApiResponse> update(String id, UpdateRoleRequest request);
  Future<ApiResponse> delete(String id);
}
