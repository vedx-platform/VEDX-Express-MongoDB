import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// =========================================================
/// LOCAL ACCOUNT MODEL (User Info + Device Token + Active Context)
/// =========================================================
class LocalAccount {
  final String userId;
  final String name;
  final String username;
  final String? avatarUrl;
  final String? token;
  final String? activeMembershipId;
  final String? activeOrganizationId;
  final String? activeCampusId;
  final String? activeRoleId;
  final String? activeRole;
  final bool active;
  final DateTime? lastUsed;

  const LocalAccount({
    required this.userId,
    this.name = '',
    this.username = '',
    this.avatarUrl,
    this.token,
    this.activeMembershipId,
    this.activeOrganizationId,
    this.activeCampusId,
    this.activeRoleId,
    this.activeRole,
    this.active = false,
    this.lastUsed,
  });

  factory LocalAccount.fromJson(dynamic json) {
    final data = JsonUtils.toMap(json);

    return LocalAccount(
      userId: JsonUtils.getString(data, 'userId') ?? '',
      name: JsonUtils.getString(data, 'name') ?? '',
      username: JsonUtils.getString(data, 'username') ?? '',
      avatarUrl: JsonUtils.getString(data, 'avatarUrl'),
      token: JsonUtils.getString(data, 'token'),
      activeMembershipId: JsonUtils.getString(data, 'activeMembershipId'),
      activeOrganizationId: JsonUtils.getString(data, 'activeOrganizationId'),
      activeCampusId: JsonUtils.getString(data, 'activeCampusId'),
      activeRoleId: JsonUtils.getString(data, 'activeRoleId'),
      activeRole: JsonUtils.getString(data, 'activeRole'),
      active: JsonUtils.getBool(data, 'active'),
      lastUsed: JsonUtils.getDateTime(data, 'lastUsed'),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'name': name,
    'username': username,
    if (avatarUrl != null) 'avatarUrl': avatarUrl,
    if (token != null) 'token': token,
    if (activeMembershipId != null) 'activeMembershipId': activeMembershipId,
    if (activeOrganizationId != null) 'activeOrganizationId': activeOrganizationId,
    if (activeCampusId != null) 'activeCampusId': activeCampusId,
    if (activeRoleId != null) 'activeRoleId': activeRoleId,
    if (activeRole != null) 'activeRole': activeRole,
    'active': active,
    if (lastUsed != null) 'lastUsed': lastUsed!.toIso8601String(),
  };

  LocalAccount copyWith({
    String? userId,
    String? name,
    String? username,
    String? avatarUrl,
    String? token,
    String? activeMembershipId,
    String? activeOrganizationId,
    String? activeCampusId,
    String? activeRoleId,
    String? activeRole,
    bool? active,
    DateTime? lastUsed,
  }) {
    return LocalAccount(
      userId: userId ?? this.userId,
      name: name ?? this.name,
      username: username ?? this.username,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      token: token ?? this.token,
      activeMembershipId: activeMembershipId ?? this.activeMembershipId,
      activeOrganizationId: activeOrganizationId ?? this.activeOrganizationId,
      activeCampusId: activeCampusId ?? this.activeCampusId,
      activeRoleId: activeRoleId ?? this.activeRoleId,
      activeRole: activeRole ?? this.activeRole,
      active: active ?? this.active,
      lastUsed: lastUsed ?? this.lastUsed,
    );
  }
}
