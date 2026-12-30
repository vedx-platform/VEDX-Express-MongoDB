import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_full_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_list_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/models/my_active_membership_model.dart';
import 'package:vedx_frontend/features/membership/data/requests/create_membership_request.dart';
import 'package:vedx_frontend/features/membership/data/requests/membership_action_reason_request.dart';
import 'package:vedx_frontend/features/membership/data/requests/update_membership_request.dart';

abstract class IMembershipRepository {
  Future<PaginatedResponse<MembershipListModel>> list({
    Map<String, dynamic>? queryParameters,
  });
  Future<PaginatedResponse<MembershipMiniModel>> listMini({
    Map<String, dynamic>? queryParameters,
  });
  Future<PaginatedResponse<MembershipListModel>> listPendingInvitations({
    Map<String, dynamic>? queryParameters,
  });
  Future<ApiResponse> acceptInvitation(String id);
  Future<ApiResponse> rejectInvitation(String id);
  Future<List<MyActiveMembershipModel>> getMyActiveMemberships({
    Map<String, dynamic>? queryParameters,
  });
  Future<ApiResponse> create(CreateMembershipRequest request);
  Future<MembershipFullModel?> getById(String id);
  Future<ApiResponse> update(String id, UpdateMembershipRequest request);
  Future<ApiResponse> activate(String id);
  Future<ApiResponse> reject(String id, MembershipActionReasonRequest request);
  Future<ApiResponse> suspend(String id, MembershipActionReasonRequest request);
  Future<ApiResponse> revoke(String id, MembershipActionReasonRequest request);
  Future<ApiResponse> delete(String id);
  Future<MembershipMiniModel?> getMiniById(String id);
  Future<Map<String, MembershipMiniModel>> getMiniByIds(List<String> ids);
}
