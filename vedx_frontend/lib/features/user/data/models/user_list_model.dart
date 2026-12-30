import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';

class UserListModel {
  final String id;
  final String name;
  final String username;
  final String? avatarUrl;
  final bool isVerified;
  final UserStatus status;

  const UserListModel({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
    required this.isVerified,
    required this.status,
  });

  factory UserListModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return UserListModel(
      id: JsonUtils.getString(map, 'id') ?? '',
      name: JsonUtils.getString(map, 'name') ?? '',
      username: JsonUtils.getString(map, 'username') ?? '',
      avatarUrl: JsonUtils.getString(map, 'avatarUrl'),
      isVerified: JsonUtils.getBool(map, 'isVerified'),
      status: UserStatus.fromValue(JsonUtils.getString(map, 'status')),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'isVerified': isVerified,
      'status': status.value,
    };
  }

  factory UserListModel.mock() {
    return UserListModel(
      id: "0",
      name: "Loading...",
      username: "Loading...",
      avatarUrl: null,
      isVerified: false,
      status: UserStatus.active,
    );
  }
}
