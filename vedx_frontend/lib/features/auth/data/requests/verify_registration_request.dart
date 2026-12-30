import 'package:vedx_frontend/shared/utils/app_masks.dart';

/// Strongly typed payload for verifying registration OTP.
class VerifyRegistrationRequest {
  final String phone;
  final String otp;

  const VerifyRegistrationRequest({required this.phone, required this.otp});

  Map<String, dynamic> toJson() {
    return {'phone': AppMasks.cleanPhone(phone), 'otp': otp.trim()};
  }
}
