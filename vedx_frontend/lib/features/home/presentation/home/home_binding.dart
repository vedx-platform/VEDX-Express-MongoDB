import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_controller.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<IMembershipRepository>(),
        Get.find<IAuthRepository>(),
      ),
    );
  }
}
