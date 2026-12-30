import 'package:get/get.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_list/organization_list_controller.dart';

class OrganizationListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => OrganizationListController());
  }
}
