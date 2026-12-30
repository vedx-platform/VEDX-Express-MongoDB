import 'package:get/get.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_list_controller.dart';

class RoleListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => RoleListController());
  }
}
