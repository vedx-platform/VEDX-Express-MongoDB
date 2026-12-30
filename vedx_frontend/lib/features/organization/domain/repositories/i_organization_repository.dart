import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_full_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_list_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/requests/create_organization_request.dart';
import 'package:vedx_frontend/features/organization/data/requests/update_organization_request.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';

abstract class IOrganizationRepository {
  Future<OrganizationMiniModel?> getMiniById(String id);
  Future<Map<String, OrganizationMiniModel>> getMiniByIds(List<String> ids);
  Future<PaginatedResponse<OrganizationMiniModel>> listMini({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  });
  Future<PaginatedResponse<OrganizationListModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<ApiResponse> create(CreateOrganizationRequest request);
  Future<OrganizationFullModel?> getById(String id);
  Future<ApiResponse> update(String id, UpdateOrganizationRequest request);
  Future<ApiResponse> verify(String id);
  Future<ApiResponse> suspend(String id);
  Future<ApiResponse> activate(String id);
  Future<ApiResponse> delete(String id);
}
