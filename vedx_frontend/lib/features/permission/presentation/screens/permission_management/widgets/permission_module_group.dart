import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/shared/enums/vedx_module_enum.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/widgets/permission_row.dart';

/// An expandable card grouping permissions by [VedxModule]. Shows the module
/// icon, label, description, and an enabled-count badge. Contains
/// [PermissionRow] children for each permission in the group.
class PermissionModuleGroup extends StatelessWidget {
  final PermissionManagementController controller;
  final VedxModule module;
  final List<Permission> permissions;
  final bool readOnly;
  final PermissionCategory category;
  final EditScope scope;

  const PermissionModuleGroup({
    super.key,
    required this.controller,
    required this.module,
    required this.permissions,
    required this.readOnly,
    required this.category,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final enabledCount = permissions
          .where((p) => controller.isPermissionAllowed(p, scope))
          .length;

      final hasChanges = permissions.any(
        (p) => controller.isPermissionChanged(p, scope),
      );

      final hasAllChanges = permissions.every(
        (p) => controller.isPermissionChanged(p, scope),
      );

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: hasAllChanges
              ? AppColors.warning(context).withValues(alpha: 0.1)
              : AppColors.surfaceContainerLow(context),
          borderRadius: AppRadius.md,
          border: Border.all(
            color: hasChanges
                ? AppColors.warning(context)
                : AppColors.outlineVariant(context),
          ),
        ),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary(context).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              module.icon,
              color: AppColors.primary(context),
              size: 20,
            ),
          ),
          title: Text(
            module.label,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          ),
          subtitle: Row(
            children: [
              Expanded(
                child: Text(
                  module.description,
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: enabledCount > 0
                      ? Colors.green.withValues(alpha: 0.1)
                      : Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$enabledCount/${permissions.length}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: enabledCount > 0
                        ? Colors.green.shade700
                        : AppColors.disabledForeground(context),
                  ),
                ),
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          children: permissions
              .map(
                (p) => PermissionRow(
                  controller: controller,
                  permission: p,
                  readOnly: readOnly,
                  category: category,
                  scope: scope,
                ),
              )
              .toList(),
        ),
      );
    });
  }
}
