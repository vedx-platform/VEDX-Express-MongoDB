import 'package:get/get.dart';
import 'package:vedx_frontend/features/role/presentation/role_form/role_form_controller.dart';

class RoleFormBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'];
    Get.lazyPut(() => RoleFormController(roleId: id));
  }
}
