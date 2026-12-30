// organization_form_binding.dart
import 'package:get/get.dart';
import 'package:vedx_frontend/features/organization/presentation/screens/organization_form/organization_form_controller.dart';

class OrganizationFormBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'];
    Get.lazyPut(() => OrganizationFormController(organizationId: id));
  }
}
