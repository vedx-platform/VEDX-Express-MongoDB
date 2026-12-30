import 'package:get/get.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_form/campus_form_controller.dart';

class CampusFormBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'];
    Get.lazyPut(() => CampusFormController(campusId: id));
  }
}
