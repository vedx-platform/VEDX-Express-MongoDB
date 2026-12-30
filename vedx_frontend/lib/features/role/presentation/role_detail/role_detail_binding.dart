import 'package:get/get.dart';
import 'package:vedx_frontend/features/role/presentation/role_detail/role_detail_controller.dart';

class RoleDetailsBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut(() => RoleDetailsController(id: id));
  }
}
