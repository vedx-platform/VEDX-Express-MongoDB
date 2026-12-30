import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_mini_model.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/data/requests/create_academic_period_request.dart';
import 'package:vedx_frontend/features/academic_period/data/requests/update_academic_period_request.dart';
import 'package:vedx_frontend/features/academic_period/domain/repositories/i_academic_period_repository.dart';

class AcademicPeriodRepository extends BaseRepository
    implements IAcademicPeriodRepository {
  AcademicPeriodRepository({super.client});

  @override
  Future<PaginatedResponse<AcademicPeriodModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.academicPeriods.list,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(
      response.data,
      AcademicPeriodModel.fromJson,
    );
  }

  @override
  Future<List<AcademicMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.academicPeriods.listMini,
      queryParameters: queryParameters,
    );
    if (response.success && response.data != null) {
      if (response.data is List) {
        return (response.data as List)
            .map((e) => AcademicMiniModel.fromJson(e))
            .toList();
      } else if (response.data is Map && response.data['docs'] != null) {
        return (response.data['docs'] as List)
            .map((e) => AcademicMiniModel.fromJson(e))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<AcademicPeriodModel?> getById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.academicPeriods.getById(id),
    );
    if (response.success && response.data != null) {
      return AcademicPeriodModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> create(CreateAcademicPeriodRequest request) async {
    return apiClient.post(
      ApiEndpoints.academicPeriods.create,
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> update(
    String id,
    UpdateAcademicPeriodRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.academicPeriods.update(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> updateStatus(
    String id,
    AcademicPeriodStatus status,
  ) async {
    return apiClient.patch(
      ApiEndpoints.academicPeriods.updateStatus(id),
      data: {'status': status.value},
    );
  }

  @override
  Future<ApiResponse> delete(String id) async {
    return apiClient.delete(ApiEndpoints.academicPeriods.delete(id));
  }
}
