import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';
import 'package:vedx_frontend/features/user/data/models/user_list_model.dart';
import 'package:vedx_frontend/features/user/presentation/user_management/user_management_controller.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/widgets/generic_list_page.dart';

class UserManagementPage extends GetView<UserManagementController> {
  const UserManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppGenericListPage<UserListModel>(
      isSliver: true,
      title: 'User Management',
      subtitle: 'Manage system users, status, and permissions',
      controller: controller.pagination,
      enableSearch: true,
      enableSorting: true,
      illustration: Icon(
        Icons.people_alt_rounded,
        size: 70,
        color: Color.alphaBlend(
          Colors.white.withValues(alpha: 0.24),
          AppColors.primary(context),
        ),
      ),
      itemBuilder: (context, user, index) {
        return AppCard(
          onTap: () {
            Get.toNamed(AppRoutes.user.details(user.id));
          },
          hasShadow: false,
          hasBorder: false,
          margin: EdgeInsets.zero,
          isTile: true,
          leading: AppAvatar(source: user.avatarUrl, fallback: user.name),
          title: user.isVerified
              ? Row(
                  children: [
                    Flexible(
                      child: Text(
                        user.name,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.labelLarge(
                          context,
                        )?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.verified_rounded,
                      color: AppColors.primary(context),
                      size: 16,
                    ),
                  ],
                )
              : user.name,
          subtitle: '@${user.username}',
          trailing: user.status != UserStatus.active
              ? AppChip(
                  label: user.status.label,
                  color: user.status.color,
                  isPill: true,
                  size: AppChipSize.small,
                )
              : null,
        );
      },
      filters: [
        Obx(() {
          final isVerified =
              controller.pagination.filters['isVerified'] == 'true';
          return FilterChip(
            label: const Text('Verified Only'),
            selected: isVerified,
            onSelected: (val) {
              if (val) {
                controller.pagination.setFilter('isVerified', 'true');
              } else {
                controller.pagination.removeFilter('isVerified');
              }
            },
          );
        }),
      ],
    );
  }
}
