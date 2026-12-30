import 'package:get/get.dart';
import 'package:vedx_frontend/features/membership/data/repositories/membership_repository.dart';
import 'package:vedx_frontend/features/permission/data/repositories/permission_repository.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/membership_permission_management/membership_permission_management_controller.dart';

class MembershipPermissionManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MembershipRepository>(() => MembershipRepository());
    Get.lazyPut<PermissionRepository>(() => PermissionRepository());
    Get.lazyPut<MembershipPermissionManagementController>(
      () => MembershipPermissionManagementController(),
    );
  }
}
