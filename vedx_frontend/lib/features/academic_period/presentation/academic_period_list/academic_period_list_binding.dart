import 'package:get/get.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_list/academic_period_list_controller.dart';

class AcademicPeriodListBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => AcademicPeriodListController());
  }
}
