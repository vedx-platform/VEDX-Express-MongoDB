import 'package:get/get.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';
import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/models/local_account.dart';
import 'package:vedx_frontend/features/auth/data/models/login_response_model.dart';

/// Pure domain service for orchestrating post-authentication session persistence and socket binding.
class AuthService {
  AuthService._();

  /// Persists authentication state (user info, token, active account, context, permissions) and triggers socket reconnection.
  static Future<void> persistSession(dynamic data) async {
    final loginResponse = LoginResponseModel.fromJson(data);
    final user = loginResponse.user;
    final token = loginResponse.token;

    if (user.id.isEmpty) {
      throw Exception('Invalid auth response: missing user id');
    }

    final existing = AuthStorage.getAccount(user.id);
    final resolvedToken = token.isNotEmpty ? token : (existing?.token ?? '');

    if (resolvedToken.isEmpty) {
      throw Exception('Invalid auth response: missing authentication token');
    }

    final account = LocalAccount(
      userId: user.id,
      name: user.name,
      username: user.username,
      avatarUrl: user.avatarUrl,
      token: resolvedToken,
      activeMembershipId:
          loginResponse.membershipId ?? existing?.activeMembershipId,
      activeOrganizationId:
          loginResponse.organizationId ?? existing?.activeOrganizationId,
      activeCampusId: loginResponse.campusId ?? existing?.activeCampusId,
      activeRoleId: loginResponse.roleId ?? existing?.activeRoleId,
      activeRole: existing?.activeRole,
      active: true,
      lastUsed: DateTime.now(),
    );

    await AuthStorage.saveAccount(account);
    await AuthStorage.setActiveAccount(user.id);

    // Synchronously hydrate permissions bitmask if returned by server
    if (loginResponse.permissions != null &&
        Get.isRegistered<PermissionService>()) {
      Get.find<PermissionService>().setPermissions(loginResponse.permissions!);
    }

    SocketService.instance.reconnect();
  }
}
