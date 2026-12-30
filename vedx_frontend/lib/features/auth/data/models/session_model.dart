import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/auth/data/enums/session_status_enum.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/role/data/models/role_mini_model.dart';

class SessionModel {
  final String id;
  final String userId;

  // Token (null when loaded from session list)
  final String? token;

  // Device info
  final String? deviceId;
  final String deviceName;
  final String? ipAddress;

  // Session lifecycle & status
  final SessionStatus status;
  final DateTime? lastActivityAt;
  final DateTime? expiresAt;
  final DateTime? createdAt;

  // Display & Identity context
  final UserMiniModel? user;
  final MembershipMiniModel? membership;
  final OrganizationMiniModel? organization;
  final CampusMiniModel? campus;
  final RoleMiniModel? role;

  const SessionModel({
    required this.id,
    this.userId = '',
    this.token,
    this.deviceId,
    this.deviceName = 'Unknown Device',
    this.ipAddress,
    this.status = SessionStatus.active,
    this.lastActivityAt,
    this.expiresAt,
    this.createdAt,
    this.user,
    this.membership,
    this.organization,
    this.campus,
    this.role,
  });

  // Getters derived from mini-models to avoid redundancy
  String? get membershipId => membership?.id;
  String? get organizationId => organization?.id;
  String? get campusId => campus?.id;
  String? get roleId => role?.id;
  String? get roleCategory => role?.category.value;

  // Convenience getters
  bool get hasTokens => token != null && token!.isNotEmpty;
  bool get isActive => status.isActive;

  /// Create from GET /sessions item (aligned with backend SessionResponseDto).
  factory SessionModel.fromSessionDTO(dynamic json) {
    final data = JsonUtils.toMap(json);

    return SessionModel(
      id: JsonUtils.getString(data, 'id') ?? '',
      userId: JsonUtils.getString(data, 'userId') ?? '',
      deviceId: JsonUtils.getString(data, 'deviceId'),
      deviceName: JsonUtils.getString(data, 'deviceName') ?? 'Unknown Device',
      ipAddress: JsonUtils.getString(data, 'ipAddress'),
      status: SessionStatus.fromString(JsonUtils.getString(data, 'status')),
      lastActivityAt: JsonUtils.getDateTime(data, 'lastActivityAt'),
      expiresAt: JsonUtils.getDateTime(data, 'expiresAt'),
      createdAt: JsonUtils.getDateTime(data, 'createdAt'),
      user: data['user'] != null ? UserMiniModel.fromJson(data['user']) : null,
      membership: data['membership'] != null
          ? MembershipMiniModel.fromJson(data['membership'])
          : null,
      organization: data['organization'] != null
          ? OrganizationMiniModel.fromJson(data['organization'])
          : null,
      campus: data['campus'] != null
          ? CampusMiniModel.fromJson(data['campus'])
          : null,
      role: data['role'] != null
          ? RoleMiniModel.fromJson(data['role'])
          : null,
    );
  }

  /// Restore from local storage.
  factory SessionModel.fromJson(dynamic json) {
    return SessionModel.fromSessionDTO(json);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    if (membershipId != null) 'membershipId': membershipId,
    if (organizationId != null) 'organizationId': organizationId,
    if (campusId != null) 'campusId': campusId,
    if (roleId != null) 'roleId': roleId,
    if (token != null) 'token': token,
    if (deviceId != null) 'deviceId': deviceId,
    'deviceName': deviceName,
    if (ipAddress != null) 'ipAddress': ipAddress,
    'status': status.value,
    if (lastActivityAt != null)
      'lastActivityAt': lastActivityAt!.toIso8601String(),
    if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
    if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    if (user != null) 'user': user!.toJson(),
    if (membership != null)
      'membership': {
        'id': membership!.id,
        'name': membership!.name,
        'code': membership!.code,
        'status': membership!.status.value,
        if (membership!.avatarUrl != null) 'avatarUrl': membership!.avatarUrl,
      },
    if (organization != null)
      'organization': {
        'id': organization!.id,
        'name': organization!.name,
        'code': organization!.code,
        'status': organization!.status.value,
        'verified': organization!.verified,
        if (organization!.logoUrl != null) 'logoUrl': organization!.logoUrl,
      },
    if (campus != null)
      'campus': {
        'id': campus!.id,
        'name': campus!.name,
        'code': campus!.code,
        'status': campus!.status.value,
        if (campus!.logoUrl != null) 'logoUrl': campus!.logoUrl,
      },
    if (role != null)
      'role': {
        'id': role!.id,
        'name': role!.name,
        'category': role!.category.value,
      },
  };

  SessionModel copyWith({
    String? id,
    String? userId,
    String? token,
    String? deviceId,
    String? deviceName,
    String? ipAddress,
    SessionStatus? status,
    DateTime? lastActivityAt,
    DateTime? expiresAt,
    DateTime? createdAt,
    UserMiniModel? user,
    MembershipMiniModel? membership,
    OrganizationMiniModel? organization,
    CampusMiniModel? campus,
    RoleMiniModel? role,
  }) {
    return SessionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      token: token ?? this.token,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      ipAddress: ipAddress ?? this.ipAddress,
      status: status ?? this.status,
      lastActivityAt: lastActivityAt ?? this.lastActivityAt,
      expiresAt: expiresAt ?? this.expiresAt,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      membership: membership ?? this.membership,
      organization: organization ?? this.organization,
      campus: campus ?? this.campus,
      role: role ?? this.role,
    );
  }

  factory SessionModel.mock() => SessionModel(
    id: '0',
    deviceName: 'Loading...',
    membership: MembershipMiniModel.mock(),
    organization: OrganizationMiniModel.mock(),
  );
}
