import 'package:get/get.dart';
import 'package:vedx_frontend/features/chat/data/models/chat_model.dart';

class ChatController extends GetxController {
  final chats = <ChatData>[
    ChatData(
      name: "Class 10-A",
      message: "Homework due tomorrow!",
      time: "10:30 AM",
      unreadCount: 2,
    ),
    ChatData(
      name: "Physics Department",
      message: "Meeting scheduled for 2 PM",
      time: "Yesterday",
      unreadCount: 0,
    ),
    ChatData(
      name: "John Doe (Teacher)",
      message: "Can you review my assignment?",
      time: "Yesterday",
      unreadCount: 0,
    ),
    ChatData(
      name: "School Admin",
      message: "Fee payment reminder",
      time: "2 days ago",
      unreadCount: 1,
    ),
  ].obs;
}
