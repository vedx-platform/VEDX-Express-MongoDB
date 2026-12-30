import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/services/permission_service.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';

enum GuardFallbackType {
  hide, // Remove the widget entirely (return SizedBox.shrink)
  disable, // Keep widget but disable interaction (e.g., AbsorbPointer / opacity)
}

class PermissionGuard extends StatelessWidget {
  /// The child widget to guard.
  final Widget child;

  /// Single permission required to display the child.
  final Permission? permission;

  /// A list of permissions, where ALL must be granted.
  final List<Permission>? allPermissions;

  /// A list of permissions, where ANY must be granted.
  final List<Permission>? anyPermissions;

  /// The minimum scope required for the specified [permission].
  final Scope? minScope;

  /// Fallback strategy if permissions are not met.
  final GuardFallbackType fallbackType;

  /// Custom fallback widget to render when denied.
  final Widget? fallbackWidget;

  const PermissionGuard({
    super.key,
    required this.child,
    this.permission,
    this.allPermissions,
    this.anyPermissions,
    this.minScope,
    this.fallbackType = GuardFallbackType.hide,
    this.fallbackWidget,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final controller = Get.find<PermissionService>();

      // Check if permissions are initialized
      if (!controller.isReady) {
        return fallbackWidget ?? const SizedBox.shrink();
      }

      bool hasPermission = true;

      // 1. Single Permission check
      if (permission != null) {
        hasPermission = controller.has(permission!);
        if (hasPermission && minScope != null) {
          final grantedScope = controller.getScope(permission!);
          hasPermission = grantedScope.value >= minScope!.value;
        }
      }

      // 2. All Permissions check
      if (hasPermission &&
          allPermissions != null &&
          allPermissions!.isNotEmpty) {
        hasPermission = controller.hasAll(allPermissions!);
      }

      // 3. Any Permissions check
      if (hasPermission &&
          anyPermissions != null &&
          anyPermissions!.isNotEmpty) {
        hasPermission = controller.hasAny(anyPermissions!);
      }

      if (hasPermission) {
        return child;
      }

      // Handle Fallback
      if (fallbackWidget != null) {
        return fallbackWidget!;
      }

      if (fallbackType == GuardFallbackType.disable) {
        return Opacity(
          opacity: 0.5,
          child: AbsorbPointer(absorbing: true, child: child),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
