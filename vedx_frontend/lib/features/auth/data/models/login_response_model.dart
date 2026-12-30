import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class LoginResponseModel {
  final String token;
  final UserMiniModel user;
  final String? membershipId;
  final String? organizationId;
  final String? campusId;
  final String? roleId;
  final String? permissions;
  final DateTime? timestamp;

  const LoginResponseModel({
    required this.token,
    required this.user,
    this.membershipId,
    this.organizationId,
    this.campusId,
    this.roleId,
    this.permissions,
    this.timestamp,
  });

  factory LoginResponseModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return LoginResponseModel(
      token: JsonUtils.getString(m, 'token') ?? '',
      user: UserMiniModel.fromJson(m['user']),
      membershipId: JsonUtils.getString(m, 'membershipId'),
      organizationId: JsonUtils.getString(m, 'organizationId'),
      campusId: JsonUtils.getString(m, 'campusId'),
      roleId: JsonUtils.getString(m, 'roleId'),
      permissions: JsonUtils.getString(m, 'permissions'),
      timestamp: JsonUtils.getDateTime(m, 'timestamp'),
    );
  }

  Map<String, dynamic> toJson() => {
    'token': token,
    'user': user.toJson(),
    if (membershipId != null) 'membershipId': membershipId,
    if (organizationId != null) 'organizationId': organizationId,
    if (campusId != null) 'campusId': campusId,
    if (roleId != null) 'roleId': roleId,
    if (permissions != null) 'permissions': permissions,
    if (timestamp != null) 'timestamp': timestamp!.toIso8601String(),
  };
}
