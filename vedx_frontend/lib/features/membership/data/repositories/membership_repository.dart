import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_full_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_list_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/models/my_active_membership_model.dart';
import 'package:vedx_frontend/features/membership/data/requests/create_membership_request.dart';
import 'package:vedx_frontend/features/membership/data/requests/membership_action_reason_request.dart';
import 'package:vedx_frontend/features/membership/data/requests/update_membership_request.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class MembershipRepository extends BaseRepository
    implements IMembershipRepository {
  MembershipRepository({super.client});

  @override
  Future<PaginatedResponse<MembershipListModel>> list({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.memberships.list,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(
      response.data,
      MembershipListModel.fromJson,
    );
  }

  @override
  Future<PaginatedResponse<MembershipMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.memberships.mini,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(
      response.data,
      MembershipMiniModel.fromJson,
    );
  }

  @override
  Future<PaginatedResponse<MembershipListModel>> listPendingInvitations({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.memberships.listPendingInvitations,
      queryParameters: queryParameters,
    );
    return PaginatedResponse.fromApi(
      response.data,
      MembershipListModel.fromJson,
    );
  }

  @override
  Future<ApiResponse> acceptInvitation(String id) async {
    return apiClient.patch(ApiEndpoints.memberships.acceptInvitation(id));
  }

  @override
  Future<ApiResponse> rejectInvitation(String id) async {
    return apiClient.patch(ApiEndpoints.memberships.rejectInvitation(id));
  }

  @override
  Future<List<MyActiveMembershipModel>> getMyActiveMemberships({
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await apiClient.get(
      ApiEndpoints.memberships.getMyActiveMemberships,
      queryParameters: queryParameters,
    );
    return JsonUtils.parseList(response.data, MyActiveMembershipModel.fromJson);
  }

  @override
  Future<ApiResponse> create(CreateMembershipRequest request) async {
    return apiClient.post(
      ApiEndpoints.memberships.create,
      data: request.toJson(),
    );
  }

  @override
  Future<MembershipFullModel?> getById(String id) async {
    final response = await apiClient.get(ApiEndpoints.memberships.getById(id));
    if (response.success && response.data != null) {
      return MembershipFullModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<ApiResponse> update(String id, UpdateMembershipRequest request) async {
    return apiClient.patch(
      ApiEndpoints.memberships.update(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> activate(String id) async {
    return apiClient.patch(ApiEndpoints.memberships.activate(id));
  }

  @override
  Future<ApiResponse> reject(
    String id,
    MembershipActionReasonRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.memberships.reject(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> suspend(
    String id,
    MembershipActionReasonRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.memberships.suspend(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> revoke(
    String id,
    MembershipActionReasonRequest request,
  ) async {
    return apiClient.patch(
      ApiEndpoints.memberships.revoke(id),
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> delete(String id) async {
    return apiClient.delete(ApiEndpoints.memberships.delete(id));
  }

  @override
  Future<MembershipMiniModel?> getMiniById(String id) async {
    final response = await apiClient.get(
      ApiEndpoints.memberships.getMiniById(id),
    );
    if (response.success && response.data != null) {
      return MembershipMiniModel.fromJson(response.data);
    }
    return null;
  }

  @override
  Future<Map<String, MembershipMiniModel>> getMiniByIds(
    List<String> ids,
  ) async {
    if (ids.isEmpty) return {};
    final response = await apiClient.get(
      ApiEndpoints.memberships.getMiniByIds(ids),
    );
    final Map<String, MembershipMiniModel> resultMap = {};
    if (response.success && response.data != null) {
      if (response.data is List) {
        for (var item in (response.data as List)) {
          final model = MembershipMiniModel.fromJson(item);
          resultMap[model.id] = model;
        }
      }
    }
    return resultMap;
  }
}
