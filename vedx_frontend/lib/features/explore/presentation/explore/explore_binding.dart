import 'package:get/get.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_controller.dart';

class ExploreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ExploreController>(() => ExploreController());
  }
}
