import 'package:get/get.dart';
import 'package:vedx_frontend/features/academic_period/presentation/academic_period_form/academic_period_form_controller.dart';

class AcademicPeriodFormBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.parameters['id'];
    Get.lazyPut(() => AcademicPeriodFormController(academicPeriodId: id));
  }
}
