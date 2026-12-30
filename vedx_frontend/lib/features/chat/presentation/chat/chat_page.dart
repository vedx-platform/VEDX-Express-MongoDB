import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/chat/data/models/chat_model.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class ChatPage extends GetView<ChatController> {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      // We'll insert the search bar into a custom header or extended app bar
      appBar: const AppAppBar(title: "Chats", showBackButton: false),
      body: Column(
        children: [
          // ================= SEARCH BAR =================
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.md,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Search conversations...",
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.onSurfaceVariant(context),
                ),
                filled: true,
                fillColor: AppColors.surfaceContainerHighest(
                  context,
                ).withValues(alpha: 0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ),

          // ================= STORIES / ONLINE =================
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              itemCount: 6, // Mock count
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(right: AppSpacing.md),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: index == 0
                                ? Colors.transparent
                                : AppColors.primary(context),
                            width: 2,
                          ),
                        ),
                        child: CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primary(
                            context,
                          ).withValues(alpha: 0.1),
                          child: index == 0
                              ? Icon(
                                  Icons.add,
                                  color: AppColors.primary(context),
                                )
                              : AppText(
                                  "U$index",
                                  styleBuilder: (context) => TextStyle(
                                    color: AppColors.primary(context),
                                  ),
                                ),
                        ),
                      ),
                      SizedBox(height: AppSpacing.xs),
                      AppText.bodyMedium(
                        index == 0 ? "My Story" : "User $index",
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          const Divider(height: 1),

          // ================= CHAT LIST =================
          Expanded(
            child: Obx(
              () => ListView.separated(
                padding: EdgeInsets.only(top: AppSpacing.sm),
                itemCount: controller.chats.length,
                separatorBuilder: (context, index) => Padding(
                  padding: EdgeInsets.only(left: 72, right: AppSpacing.md),
                  child: Divider(
                    height: 1,
                    color: AppColors.outline(context).withValues(alpha: 0.1),
                  ),
                ),
                itemBuilder: (context, index) {
                  final chat = controller.chats[index];
                  return _ChatTile(chat: chat);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final ChatData chat;

  const _ChatTile({required this.chat});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {},
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            // AVATAR
            Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primary(
                    context,
                  ).withValues(alpha: 0.1),
                  child: AppText(
                    chat.name[0],
                    styleBuilder: (context) => TextStyle(
                      color: AppColors.primary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (chat.unreadCount > 0)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: AppColors.success(context),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surface(context),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(width: AppSpacing.md),

            // CONTENT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      AppText.bodyLarge(
                        chat.name,
                        fontWeight: chat.unreadCount > 0
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                      AppText.bodySmall(
                        chat.time,
                        color: chat.unreadCount > 0
                            ? AppColors.primary(context)
                            : AppColors.onSurfaceVariant(context),
                        fontWeight: chat.unreadCount > 0
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: AppText.bodySmall(
                          chat.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: chat.unreadCount > 0
                              ? AppColors.onSurface(context)
                              : AppColors.onSurfaceVariant(context),
                          fontWeight: chat.unreadCount > 0
                              ? FontWeight.w500
                              : FontWeight.normal,
                        ),
                      ),
                      if (chat.unreadCount > 0)
                        Container(
                          margin: const EdgeInsets.only(left: 8),
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary(context),
                            shape: BoxShape.circle,
                          ),
                          child: AppText(
                            chat.unreadCount.toString(),
                            styleBuilder: (context) => const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
