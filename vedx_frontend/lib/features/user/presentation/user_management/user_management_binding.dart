import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/features/user/presentation/user_management/user_management_controller.dart';

class UserManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserManagementController>(
      () => UserManagementController(Get.find<IUserRepository>()),
    );
  }
}
