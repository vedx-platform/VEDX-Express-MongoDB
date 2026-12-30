import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';

class PermissionMiddleware extends GetMiddleware {
  final Permission? requiredPermission;
  final List<Permission>? requiredAnyPermissions;
  final List<Permission>? requiredAllPermissions;

  PermissionMiddleware({
    this.requiredPermission,
    this.requiredAnyPermissions,
    this.requiredAllPermissions,
  });

  @override
  int get priority => 10;

  @override
  RouteSettings? redirect(String? route) {
    // 1️⃣ Check authentication state first
    if (!AuthStorage.isLoggedIn) {
      return RouteSettings(name: AppRoutes.auth.login);
    }

    final perm = Get.find<PermissionService>();

    // 2️⃣ If permissions are not loaded yet
    if (!perm.isReady) {
      // Allow navigation; the page wrapper (PermissionProtectedPage)
      // will handle the loading and reactive checks.
      return null;
    }

    // 3️⃣ Verify permissions
    bool hasAccess = true;

    if (requiredPermission != null) {
      hasAccess = perm.has(requiredPermission!);
    }
    if (hasAccess &&
        requiredAllPermissions != null &&
        requiredAllPermissions!.isNotEmpty) {
      hasAccess = perm.hasAll(requiredAllPermissions!);
    }
    if (hasAccess &&
        requiredAnyPermissions != null &&
        requiredAnyPermissions!.isNotEmpty) {
      hasAccess = perm.hasAny(requiredAnyPermissions!);
    }

    if (!hasAccess) {
      return RouteSettings(name: AppRoutes.common.permissionDenied);
    }

    return null;
  }
}
