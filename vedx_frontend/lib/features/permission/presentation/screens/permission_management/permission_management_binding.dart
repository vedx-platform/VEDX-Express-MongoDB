import 'package:get/get.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';

class PermissionManagementBinding extends Bindings {
  @override
  void dependencies() {
    final args = Get.arguments;
    final String userId;
    if (args is Map) {
      userId = args['userId'] ?? AuthStorage.activeUserId ?? '';
    } else if (args is String) {
      userId = args;
    } else {
      userId = AuthStorage.activeUserId ?? '';
    }

    Get.lazyPut<PermissionManagementController>(
      () => PermissionManagementController(userId: userId),
      tag: userId,
    );
  }
}
