import 'package:get/get.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_detail/campus_detail_controller.dart';

class CampusDetailsBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut(() => CampusDetailsController(id: id));
  }
}
