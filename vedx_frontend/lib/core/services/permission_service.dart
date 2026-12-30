import 'dart:async';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/socket/socket_service.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';

/// Realtime permission service with cached lookups for peak performance.
class PermissionService extends GetxService {
  static PermissionService get to => Get.find<PermissionService>();

  final Rx<BigInt> _permissions = BigInt.zero.obs;
  final RxBool _initialized = false.obs;
  StreamSubscription<String>? _socketSub;

  // Cached structures for O(1) runtime validation
  final Set<Permission> _activePermissions = {};
  final Map<Permission, Scope> _cachedScopes = {};

  @override
  void onInit() {
    super.onInit();
    _socketSub = SocketService.instance.permissionsStream.listen((perms) {
      setPermissions(perms);
    });
  }

  @override
  void onClose() {
    _socketSub?.cancel();
    super.onClose();
  }

  bool get isReady => _initialized.value;
  BigInt get permissions => _permissions.value;

  List<Permission> get active => Permission.fromValue(_permissions.value);

  void setPermissions(String value) {
    final parsed = BigInt.tryParse(value) ?? BigInt.zero;

    // Refresh cached lookups
    _activePermissions.clear();
    _cachedScopes.clear();

    final (allowedMap, scopeMap) = Permission.decodeMask(value);
    allowedMap.forEach((p, isAllowed) {
      if (isAllowed) {
        _activePermissions.add(p);
        _cachedScopes[p] = scopeMap[p] ?? Scope.self;
      }
    });

    _initialized.value = true;
    _permissions.value = parsed;
    _permissions.refresh();
  }

  void markLoading() => _initialized.value = false;

  void clear() {
    _permissions.value = BigInt.zero;
    _activePermissions.clear();
    _cachedScopes.clear();
    _initialized.value = false;
  }

  /// O(1) check if a permission is granted
  bool has(Permission p) {
    // Read reactive value to register GetX/Obx dependency
    final _ = permissions;
    if (!isReady) return false;
    return _activePermissions.contains(p);
  }

  /// O(1) check for the scope of a permission
  Scope getScope(Permission p) {
    // Read reactive value to register GetX/Obx dependency
    final _ = permissions;
    if (!isReady) return Scope.self;
    return _cachedScopes[p] ?? Scope.self;
  }

  bool hasAny(List<Permission> list) => isReady && list.any(has);

  bool hasAll(List<Permission> list) => isReady && list.every(has);
}
