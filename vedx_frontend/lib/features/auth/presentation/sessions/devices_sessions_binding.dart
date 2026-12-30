import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/auth/presentation/sessions/devices_sessions_controller.dart';

class DevicesSessionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DevicesSessionsController>(
      () => DevicesSessionsController(Get.find<IAuthRepository>()),
    );
  }
}
