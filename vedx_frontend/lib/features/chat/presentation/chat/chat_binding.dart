import 'package:get/get.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_controller.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ChatController>(() => ChatController());
  }
}
