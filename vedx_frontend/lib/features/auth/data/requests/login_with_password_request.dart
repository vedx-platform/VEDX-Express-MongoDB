import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed payload for logging in with password.
class LoginWithPasswordRequest {
  final String identifier;
  final String password;
  final String? challengeToken;

  const LoginWithPasswordRequest({
    required this.identifier,
    required this.password,
    this.challengeToken,
  });

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'username': identifier.trim(),
      'password': password,
      'challengeToken': challengeToken,
    });
  }
}
