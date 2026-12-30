import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_full_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_list_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/campus/data/requests/create_campus_request.dart';
import 'package:vedx_frontend/features/campus/data/requests/update_campus_request.dart';
import 'package:vedx_frontend/features/campus/data/requests/update_campus_schedule_request.dart';

abstract class ICampusRepository {
  Future<List<CampusMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  });
  Future<CampusMiniModel?> getMiniById(String id);
  Future<Map<String, CampusMiniModel>> getMiniByIds(List<String> ids);
  Future<PaginatedResponse<CampusListModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<ApiResponse> create(CreateCampusRequest request);
  Future<CampusFullModel?> getById(String id);
  Future<ApiResponse> getStatus(String id);
  Future<ApiResponse> update(String id, UpdateCampusRequest request);
  Future<ApiResponse> updateSchedule(
    String id,
    UpdateCampusScheduleRequest request,
  );
  Future<ApiResponse> setPrimaryCampus(String id);
  Future<ApiResponse> delete(String id);
}
