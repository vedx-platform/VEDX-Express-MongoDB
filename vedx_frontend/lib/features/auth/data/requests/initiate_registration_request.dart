import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';

/// Strongly typed payload for initiating registration.
class InitiateRegistrationRequest {
  final String name;
  final String phone;
  final String aadhaar;
  final String password;
  final DateTime dob;
  final Gender gender;

  const InitiateRegistrationRequest({
    required this.name,
    required this.phone,
    required this.aadhaar,
    required this.password,
    required this.dob,
    required this.gender,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name.trim(),
      'phone': AppMasks.cleanPhone(phone),
      'aadhaar': AppMasks.cleanAadhaar(aadhaar),
      'password': password,
      'dob': dob.toIso8601String(),
      'gender': gender.value,
    };
  }
}
