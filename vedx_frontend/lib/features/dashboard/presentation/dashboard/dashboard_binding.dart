import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_controller.dart';
import 'package:vedx_frontend/features/dashboard/presentation/dashboard/dashboard_controller.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_controller.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_controller.dart';
import 'package:vedx_frontend/features/membership/domain/repositories/i_membership_repository.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_controller.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());

    Get.lazyPut<HomeController>(
      () => HomeController(
        Get.find<IMembershipRepository>(),
        Get.find<IAuthRepository>(),
      ),
    );

    Get.lazyPut<ChatController>(() => ChatController());
    Get.lazyPut<ExploreController>(() => ExploreController());

    Get.lazyPut<UserDetailsController>(
      () => UserDetailsController(Get.find<IUserRepository>()),
      fenix: true,
    );
  }
}
