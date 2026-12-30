import 'package:get/get.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_binding.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_page.dart';

class ChatPages {
  ChatPages._();

  static final routes = <GetPage>[
    GetPage(
      name: '/chat',
      page: () => const ChatPage(),
      binding: ChatBinding(),
    ),
  ];
}
