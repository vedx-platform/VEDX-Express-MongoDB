import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/core/storage/models/local_account.dart';
import 'package:vedx_frontend/features/auth/presentation/linked_accounts/linked_accounts_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class LinkedAccountsPage extends GetView<LinkedAccountsController> {
  const LinkedAccountsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        slivers: [
          AppAppBar(
            isSliver: true,
            title: 'Linked Accounts',
            subtitle: 'Switch or link additional user accounts',
            illustration: Icon(
              Icons.supervisor_account_rounded,
              size: 70,
              color: Colors.white.withValues(alpha: 0.24),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                    () => Column(
                      children: controller.accounts.map((acc) {
                        final isActive = acc.userId == AuthStorage.activeUserId;
                        final accountUser = controller.accountUsers[acc.userId];
                        final name = accountUser?.name ?? 'Account';
                        final username = accountUser?.username;
                        final avatarUrl = accountUser?.avatarUrl;
                        final initials = name.isNotEmpty ? name : '?';

                        return AppCard(
                          leading: AppAvatar(
                            source: avatarUrl,
                            fallback: initials,
                          ),
                          title: name,
                          subtitle: isActive
                              ? "Active Session"
                              : "@${username ?? acc.userId}",
                          isTile: true,
                          trailing: isActive
                              ? Icon(
                                  Icons.check_circle,
                                  color: AppColors.primary(context),
                                )
                              : IconButton(
                                  icon: Icon(
                                    Icons.more_vert,
                                    color: AppColors.onSurfaceVariant(context),
                                  ),
                                  onPressed: () =>
                                      _showAccountOptions(context, acc),
                                ),
                          onTap: () {
                            if (!isActive) {
                              controller.switchAccountUser(acc.userId);
                            }
                          },
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  AppButton(
                    label: "Add another account",
                    trailing: Icons.add,
                    onPressed: () => controller.addAccount(),
                    variant: AppButtonVariant.outlined,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAccountOptions(BuildContext context, LocalAccount account) {
    final accountUser = controller.accountUsers[account.userId];
    final name = accountUser?.name ?? 'Account';

    AppBottomSheet.show(
      context: context,
      title: name,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.logout),
            title: const AppText.bodyMedium("Remove Account"),
            subtitle: const AppText.labelSmall(
              "Remove this account from this device",
            ),
            onTap: () {
              Navigator.of(context).pop();
              controller.removeAccount(account.userId);
            },
          ),
        ],
      ),
    );
  }
}
