import 'package:vedx_frontend/core/api/api_response.dart';
import 'package:vedx_frontend/features/auth/data/enums/otp_purpose_enum.dart';
import 'package:vedx_frontend/features/auth/data/requests/change_password_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/complete_registration_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/get_login_accounts_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/login_with_password_request.dart';
import 'package:vedx_frontend/features/auth/data/requests/reset_password_request.dart';

abstract class IAuthRepository {
  Future<ApiResponse> completeRegistration(CompleteRegistrationRequest request);
  Future<ApiResponse> getLoginAccounts(GetLoginAccountsRequest request);
  Future<ApiResponse> loginWithPassword(LoginWithPasswordRequest request);
  Future<ApiResponse> switchMembership(String membershipId);
  Future<ApiResponse> getActiveSessions();
  Future<ApiResponse> revokeSession(String sessionId);
  Future<void> logout();
  Future<void> logoutAll();
  Future<ApiResponse> changePassword(ChangePasswordRequest request);
  Future<ApiResponse> resetPassword(ResetPasswordRequest request);
  Future<ApiResponse> getMe({bool forceRefresh = false});
  Future<ApiResponse> getMeWithToken(String token);
  Future<ApiResponse> sendOtp(String phone, OtpPurpose purpose);
  Future<ApiResponse> resendOtp(String phone, OtpPurpose purpose);
  Future<ApiResponse> verifyOtp(String phone, OtpPurpose purpose, String otp);
}
