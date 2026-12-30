import 'package:vedx_frontend/core/api/api_endpoints.dart';
import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/core/repositories/base_repository.dart';
import 'package:vedx_frontend/core/services/auth_service.dart';
import 'package:vedx_frontend/core/services/session_service.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/data/requests/change_password_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/complete_registration_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/get_login_accounts_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/login_with_password_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/reset_password_request.dart';
import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class AuthRepository extends BaseRepository implements IAuthRepository {
  AuthRepository({super.client});

  // --- Registration ---------------------------------------

  @override
  Future<ApiResponse> completeRegistration(
    CompleteRegistrationRequest request,
  ) async {
    return apiClient.post(
      ApiEndpoints.auth.completeRegistration,
      data: request.toJson(),
    );
  }

  // --- Login ----------------------------------------------

  @override
  Future<ApiResponse> getLoginAccounts(
    GetLoginAccountsRequest request,
  ) async {
    return apiClient.post(
      ApiEndpoints.auth.getLoginAccounts,
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> loginWithPassword(
    LoginWithPasswordRequest request,
  ) async {
    final res = await apiClient.post(
      ApiEndpoints.auth.loginWithPassword,
      data: request.toJson(),
    );

    if (res.success && res.data != null) {
      await _persistAuth(res.data);
    }

    return res;
  }

  // --- Membership Switch ----------------------------------

  @override
  Future<ApiResponse> switchMembership(String membershipId) async {
    final res = await apiClient.post(
      ApiEndpoints.auth.switchMembership,
      data: {'membershipId': membershipId},
    );

    if (res.success && res.data != null) {
      final map = JsonUtils.toMap(res.data);
      await AuthStorage.setActiveMembershipContext(
        membershipId: JsonUtils.getString(map, 'membershipId') ?? membershipId,
        organizationId: JsonUtils.getString(map, 'organizationId'),
        campusId: JsonUtils.getString(map, 'campusId'),
        roleId: JsonUtils.getString(map, 'roleId'),
      );
      SocketService.instance.reconnect();
    }

    return res;
  }

  // --- Session Management ---------------------------------

  @override
  Future<ApiResponse> getActiveSessions() {
    return apiClient.get(ApiEndpoints.sessions.getActiveSessions);
  }

  @override
  Future<ApiResponse> revokeSession(String sessionId) async {
    final response = await apiClient.delete(
      ApiEndpoints.sessions.revokeSession(sessionId),
    );
    return response;
  }

  // --- Logout ---------------------------------------------

  @override
  Future<void> logout() async {
    try {
      await apiClient.post(ApiEndpoints.sessions.logout);
    } catch (_) {}
    await SessionService.logout();
  }

  @override
  Future<void> logoutAll() async {
    try {
      await apiClient.post(ApiEndpoints.sessions.logoutAll);
    } catch (_) {}
    await SessionService.logout();
  }

  // --- Password Management --------------------------------

  @override
  Future<ApiResponse> changePassword(ChangePasswordRequest request) {
    return apiClient.post(
      ApiEndpoints.auth.changePassword,
      data: request.toJson(),
    );
  }

  @override
  Future<ApiResponse> resetPassword(ResetPasswordRequest request) {
    return apiClient.post(
      ApiEndpoints.auth.resetPassword,
      data: request.toJson(),
    );
  }

  // --- Me -------------------------------------------------

  @override
  Future<ApiResponse> getMe({bool forceRefresh = false}) async {
    return apiClient.get(ApiEndpoints.auth.getMe, forceRefresh: forceRefresh);
  }

  @override
  Future<ApiResponse> getMeWithToken(String token) async {
    return apiClient.get(ApiEndpoints.auth.getMe);
  }

  // --- Centralized OTP Module API Calls -------------------

  @override
  Future<ApiResponse> sendOtp(String phone, OtpPurpose purpose) {
    return apiClient.post(
      ApiEndpoints.otp.send,
      data: {'phone': phone, 'purpose': purpose.value},
    );
  }

  @override
  Future<ApiResponse> resendOtp(String phone, OtpPurpose purpose) {
    return apiClient.post(
      ApiEndpoints.otp.resend,
      data: {'phone': phone, 'purpose': purpose.value},
    );
  }

  @override
  Future<ApiResponse> verifyOtp(String phone, OtpPurpose purpose, String otp) {
    return apiClient.post(
      ApiEndpoints.otp.verify,
      data: {'phone': phone, 'purpose': purpose.value, 'otp': otp},
    );
  }

  // -------------------------------------------------------
  Future<void> _persistAuth(dynamic data) async {
    await AuthService.persistSession(data);
  }
}
