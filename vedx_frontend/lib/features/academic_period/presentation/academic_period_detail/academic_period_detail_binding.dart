import 'package:get/get.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_detail/academic_period_detail_controller.dart';

class AcademicPeriodDetailsBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'] ?? '';
    Get.lazyPut(() => AcademicPeriodDetailsController(id: id));
  }
}
