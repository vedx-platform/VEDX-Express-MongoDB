import 'package:get/get.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_list/campus_list_controller.dart';

class CampusListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CampusListController());
  }
}
