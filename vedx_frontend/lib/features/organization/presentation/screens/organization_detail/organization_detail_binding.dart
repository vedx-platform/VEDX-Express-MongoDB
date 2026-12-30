import 'package:get/get.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_detail/organization_detail_controller.dart';

class OrganizationDetailsBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut(() => OrganizationDetailsController(id: id));
  }
}
