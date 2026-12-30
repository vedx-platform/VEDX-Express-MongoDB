import 'package:get/get.dart';
import 'package:vedx_frontend/features/auth/domain/repositories/i_auth_repository.dart';
import 'package:vedx_frontend/features/auth/presentation/linked_accounts/linked_accounts_controller.dart';
import 'package:vedx_frontend/features/user/domain/repositories/i_user_repository.dart';

class LinkedAccountsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<LinkedAccountsController>(
      () => LinkedAccountsController(
        Get.find<IAuthRepository>(),
        Get.find<IUserRepository>(),
      ),
    );
  }
}
