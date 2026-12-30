import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/role/data/enums/membership_role.dart';
import 'package:vedx_frontend/features/role/data/models/role_list_model.dart';
import 'package:vedx_frontend/features/role/presentation/role_list/role_list_controller.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class RoleTileCard extends StatelessWidget {
  final RoleListModel role;
  final VoidCallback? onTap;

  const RoleTileCard({super.key, required this.role, this.onTap});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<RoleListController>();
    final category = role.category;

    return AppCard(
      isTile: true,
      onTap: onTap,
      leading: category.icon,
      leadingColor: category.color,
      title: role.name,
      subtitle: Wrap(
        spacing: AppSpacing.xs,
        runSpacing: AppSpacing.xxs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          AppChip(
            label: category.label,
            color: category.color,
            isPill: true,
            size: AppChipSize.small,
          ),
          if (category == MembershipRole.organizationAdmin ||
              category == MembershipRole.campusAdmin)
            AppChip(
              label: 'Admin',
              color: AppColors.error(context),
              isPill: true,
              size: AppChipSize.small,
            ),
          if (role.attendanceRequired)
            AppChip(
              label: 'Attendance Required',
              color: AppColors.info(context),
              isPill: true,
              size: AppChipSize.small,
            ),
        ],
      ),
      trailing: _buildActions(context, controller),
      child: (role.description != null && role.description!.isNotEmpty)
          ? AppText.bodySmall(
              role.description!,
              color: AppColors.onSurfaceVariant(context),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            )
          : null,
    );
  }

  Widget _buildActions(BuildContext context, RoleListController controller) {
    return InkWell(
      borderRadius: AppRadius.full,
      onTap: () {
        AppBottomSheet.show<void>(
          context: context,
          title: role.name,
          showCloseButton: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  Icons.info_outline,
                  color: AppColors.onSurfaceVariant(context),
                ),
                title: const AppText.bodyMedium('View Details'),
                onTap: () {
                  Navigator.of(context).pop();
                  Get.toNamed(AppRoutes.role.details(role.id));
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.edit_outlined,
                  color: AppColors.onSurfaceVariant(context),
                ),
                title: const AppText.bodyMedium('Edit Role'),
                onTap: () {
                  Navigator.of(context).pop();
                  Get.toNamed(AppRoutes.role.edit(role.id));
                },
              ),
              const Divider(),
              ListTile(
                leading: Icon(
                  Icons.delete_outline,
                  color: AppColors.error(context),
                ),
                title: AppText.bodyMedium(
                  'Delete',
                  color: AppColors.error(context),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  controller.delete(context, role.id);
                },
              ),
            ],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.xs),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerHigh(context),
          shape: BoxShape.circle,
        ),
        child: Icon(
          Icons.more_vert,
          color: AppColors.onSurfaceVariant(context),
          size: AppIconSize.sm,
        ),
      ),
    );
  }
}
