import 'package:get/get.dart';
import 'package:vedx_frontend/features/downloads/presentation/downloads/downloads_controller.dart';

class DownloadsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DownloadsController>(() => DownloadsController());
  }
}
