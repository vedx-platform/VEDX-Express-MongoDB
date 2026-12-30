import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_full_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_list_model.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/organization/data/requests/create_organization_request.dart';
import 'package:vedx_frontend/features/organization/data/requests/update_organization_request.dart';
import 'package:vedx_frontend/features/organization/domain/repositories/i_organization_repository.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';

class OrganizationRepository extends BaseRepository
    implements IOrganizationRepository {
  OrganizationRepository({super.client});

  @override
  Future<OrganizationMiniModel?> getMiniById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.organizations.getMiniById(id),
    );
    if (response.success && response.data != null) {
      return OrganizationMiniModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<Map<String, OrganizationMiniModel>> getMiniByIds(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return {};
    final response = await apiClient.get(
      ApiEndpoints.organizations.getMiniByIds(ids),
    );
    final Map<String, OrganizationMiniModel> resultMap = {};
    if (response.success && response.data != null) {
      if (response.data is List) {
        for (var item in (response.data as List)) {
          final model = OrganizationMiniModel.fromJson(item);
          resultMap[model.id] = model;
        }
      }
    }
    return resultMap;
  }

  @override
  Future<PaginatedResponse<OrganizationMiniModel>> listMini({
    String? cursor,
    String? search,
    Map<String, dynamic>? filters,
    SortOrder? sortOrder,
  }) async {
    final queryParams = <String, dynamic>{};
    if (cursor != null) queryParams['cursor'] = cursor;
    if (search != null) queryParams['search'] = search;
    if (filters != null) queryParams.addAll(filters);
    if (sortOrder != null) queryParams['sortOrder'] = sortOrder.name;

    final response = await apiClient.get(
      ApiEndpoints.organizations.listMini,
      queryParameters: queryParams,
    );

    return PaginatedResponse.fromApi(
      response.data,
      OrganizationMiniModel.fromJson,
    );
  }

  @override
  Future<PaginatedResponse<OrganizationListModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.organizations.list,
      queryParameters: queryParameters,
    );

    return PaginatedResponse.fromApi(
      response.data,
      OrganizationListModel.fromJson,
    );
  }

  @override
  Future<ApiResponse> create(CreateOrganizationRequest request) async {
    return apiClient.post(
      ApiEndpoints.organizations.create,
      data: request.toJson(),
    );
  }

  @override
  Future<OrganizationFullModel?> getById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.organizations.getById(id),
    );
    if (response.success && response.data != null) {
      return OrganizationFullModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> update(
    String id,
    UpdateOrganizationRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.organizations.update(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> verify(String id) async {
    return apiClient.patch(ApiEndpoints.organizations.verify(id));
  }

  @override
  Future<ApiResponse> suspend(String id) async {
    return apiClient.patch(ApiEndpoints.organizations.suspend(id));
  }

  @override
  Future<ApiResponse> activate(String id) async {
    return apiClient.patch(ApiEndpoints.organizations.activate(id));
  }

  @override
  Future<ApiResponse> delete(String id) async {
    return apiClient.delete(ApiEndpoints.organizations.delete(id));
  }
}
