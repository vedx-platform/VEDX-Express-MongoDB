import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';

class UserMiniModel {
  final String id;
  final String name;
  final String username;
  final UserStatus status;
  final bool isVerified;
  final String? avatarUrl;

  const UserMiniModel({
    required this.id,
    required this.name,
    required this.username,
    required this.status,
    required this.isVerified,
    this.avatarUrl,
  });

  factory UserMiniModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return UserMiniModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      username: JsonUtils.getString(m, 'username') ?? '',
      status: UserStatus.fromValue(JsonUtils.getString(m, 'status')),
      isVerified: JsonUtils.getBool(m, 'isVerified'),
      avatarUrl: JsonUtils.getString(m, 'avatarUrl'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'status': status.value,
    'isVerified': isVerified,
    if (avatarUrl != null) 'avatarUrl': avatarUrl,
  };

  factory UserMiniModel.mock() {
    return const UserMiniModel(
      id: "0",
      name: "Loading...",
      username: "Loading...",
      status: UserStatus.active,
      isVerified: false,
    );
  }
}
