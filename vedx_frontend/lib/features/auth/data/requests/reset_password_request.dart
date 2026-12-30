import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed payload for resetting password via forgot password flow.
class ResetPasswordRequest {
  final String challengeToken;
  final String newPassword;
  final String? aadhaar;

  const ResetPasswordRequest({
    required this.challengeToken,
    required this.newPassword,
    this.aadhaar,
  });

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'challengeToken': challengeToken,
      'newPassword': newPassword,
      'aadhaar': aadhaar?.replaceAll(' ', '').trim(),
    });
  }
}
