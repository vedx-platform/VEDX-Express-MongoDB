import 'package:vedx_frontend/shared/utils/app_masks.dart';

/// Strongly typed payload for verifying login OTP.
class VerifyLoginOTPRequest {
  final String phone;
  final String token;
  final String otp;

  const VerifyLoginOTPRequest({
    required this.phone,
    required this.token,
    required this.otp,
  });

  Map<String, dynamic> toJson() {
    return {'phone': AppMasks.cleanPhone(phone), 'token': token, 'otp': otp.trim()};
  }
}
