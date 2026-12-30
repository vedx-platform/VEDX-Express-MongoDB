import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/academic_period/data/enums/academic_period_status.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_mini_model.dart';
import 'package:vedx_frontend/features/academic_period/data/models/academic_period_model.dart';
import 'package:vedx_frontend/features/academic_period/data/requests/create_academic_period_request.dart';
import 'package:vedx_frontend/features/academic_period/data/requests/update_academic_period_request.dart';

abstract class IAcademicPeriodRepository {
  Future<PaginatedResponse<AcademicPeriodModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<List<AcademicMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  });
  Future<AcademicPeriodModel?> getById(String id);
  Future<ApiResponse> create(CreateAcademicPeriodRequest request);
  Future<ApiResponse> update(String id, UpdateAcademicPeriodRequest request);
  Future<ApiResponse> updateStatus(String id, AcademicPeriodStatus status);
  Future<ApiResponse> delete(String id);
}
