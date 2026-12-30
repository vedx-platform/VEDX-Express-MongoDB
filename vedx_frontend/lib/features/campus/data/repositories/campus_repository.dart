import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_full_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/campus/data/requests/create_campus_request.dart';
import 'package:vedx_frontend/features/campus/data/requests/update_campus_request.dart';
import 'package:vedx_frontend/features/campus/data/requests/update_campus_schedule_request.dart';
import 'package:vedx_frontend/features/campus/domain/repositories/i_campus_repository.dart';

class CampusRepository extends BaseRepository implements ICampusRepository {
  CampusRepository({super.client});

  @override
  Future<List<CampusMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.campuses.listMini,
      queryParameters: queryParameters,
    );
    if (response.success && response.data != null) {
      if (response.data is List) {
        return (response.data as List)
            .map((e) => CampusMiniModel.fromJson(e))
            .toList();
      } else if (response.data is Map && response.data['docs'] != null) {
        return (response.data['docs'] as List)
            .map((e) => CampusMiniModel.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<CampusMiniModel?> getMiniById(String id) async {
    final response = await apiClient.get(ApiEndpoints.campuses.getMiniById(id));
    if (response.success && response.data != null) {
      return CampusMiniModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<Map<String, CampusMiniModel>> getMiniByIds(List<String> ids) async {
    if (ids.isEmpty) return {};
    final response = await apiClient.get(
      ApiEndpoints.campuses.getMiniByIds(ids),
    );
    final Map<String, CampusMiniModel> resultMap = {};
    if (response.success && response.data != null) {
      if (response.data is List) {
        for (var item in (response.data as List)) {
          final model = CampusMiniModel.fromJson(item);
          resultMap[model.id] = model;
        }
      }
    }
    return resultMap;
  }

  @override
  Future<PaginatedResponse<CampusListModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.campuses.list,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(response.data, CampusListModel.fromJson);
  }

  @override
  Future<ApiResponse> create(CreateCampusRequest request) async {
    return apiClient.post(ApiEndpoints.campuses.create, data: request.toJson());
  }

  @override
  Future<CampusFullModel?> getById(String id) async {
    final response = await apiClient.get(ApiEndpoints.campuses.getById(id));
    if (response.success && response.data != null) {
      return CampusFullModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> getStatus(String id) async {
    return apiClient.get(ApiEndpoints.campuses.getStatus(id));
  }

  @override
  Future<ApiResponse> update(String id, UpdateCampusRequest request) async {
    return apiClient.patch(
      ApiEndpoints.campuses.update(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> updateSchedule(
    String id,
    UpdateCampusScheduleRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.campuses.updateSchedule(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> setPrimaryCampus(String id) async {
    return apiClient.patch(ApiEndpoints.campuses.setPrimary(id));
  }

  @override
  Future<ApiResponse> delete(String id) async {
    return apiClient.delete(ApiEndpoints.campuses.delete(id));
  }
}
