import 'package:vedx_frontend/features/user/data/enums/gender.dart';

class CompleteRegistrationRequest {
  final String challengeToken;
  final String aadhaar;
  final String name;
  final String password;
  final Gender gender;
  final DateTime dob;

  const CompleteRegistrationRequest({
    required this.challengeToken,
    required this.aadhaar,
    required this.name,
    required this.password,
    required this.gender,
    required this.dob,
  });

  Map<String, dynamic> toJson() {
    return {
      'challengeToken': challengeToken,
      'aadhaar': aadhaar.replaceAll(' ', '').trim(),
      'name': name.trim(),
      'password': password,
      'gender': gender.name.toUpperCase(),
      'dob': dob.toIso8601String().split('T')[0],
    };
  }
}
