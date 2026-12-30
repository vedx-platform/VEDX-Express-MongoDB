import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

/// A single permission row within a [PermissionModuleGroup]. Shows the
/// permission icon, label, description, a toggle switch (or read-only badge),
/// and scope selection chips when the permission is enabled.
class PermissionRow extends StatelessWidget {
  final PermissionManagementController controller;
  final Permission permission;
  final bool readOnly;
  final PermissionCategory category;
  final EditScope scope;

  const PermissionRow({
    super.key,
    required this.controller,
    required this.permission,
    required this.readOnly,
    required this.category,
    required this.scope,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isAllowed = controller.isPermissionAllowed(permission, scope);
      final currentScope = controller.getPermissionScope(permission, scope);
      final assignableScopes = controller.getAssignableScopes(
        permission,
        category,
      );

      final canEdit =
          !readOnly &&
          controller.canModifyPermission(permission, scope) &&
          assignableScopes.isNotEmpty;

      final changed = controller.isPermissionChanged(permission, scope);
      final originalScopeVal = controller.getOriginalScope(permission, scope);

      return Opacity(
        opacity: canEdit || readOnly ? 1.0 : 0.5,
        child: AppCard(
          color: changed
              ? AppColors.warning(context).withValues(alpha: 0.1)
              : AppColors.surface(context),
          margin: const EdgeInsets.symmetric(vertical: 4),
          border: Border.all(
            color: changed
                ? AppColors.warning(context)
                : Theme.of(context).dividerColor.withValues(alpha: 0.5),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    permission.icon,
                    size: 20,
                    color: isAllowed
                        ? AppColors.primary(context)
                        : Theme.of(context).iconTheme.color,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          permission.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (permission.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            permission.description,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(fontSize: 11),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (readOnly)
                    _buildReadOnlyBadge(context, isAllowed)
                  else
                    Switch.adaptive(
                      value: isAllowed,
                      onChanged: canEdit
                          ? (val) => controller.togglePermission(
                              permission,
                              scope,
                              val,
                            )
                          : null,
                    ),
                ],
              ),
              if (isAllowed) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Scope",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (readOnly)
                      _buildScopeReadOnlyBadge(context, currentScope)
                    else
                      Expanded(
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 4,
                          children: assignableScopes.map((scopeVal) {
                            final isSelected = scopeVal == currentScope;
                            final isOriginal = scopeVal == originalScopeVal;
                            return AppChip(
                              label: scopeVal.label,
                              variant: isSelected
                                  ? AppChipVariant.filled
                                  : (isOriginal
                                        ? AppChipVariant.outline
                                        : AppChipVariant.soft),
                              color: isSelected
                                  ? null
                                  : (isOriginal
                                        ? AppColors.primary(context)
                                        : AppColors.onSurfaceVariant(context)),
                              size: AppChipSize.small,
                              onTap: canEdit
                                  ? () => controller.updateScope(
                                      permission,
                                      scope,
                                      scopeVal,
                                    )
                                  : null,
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      );
    });
  }

  Widget _buildReadOnlyBadge(BuildContext context, bool isAllowed) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isAllowed
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        isAllowed ? 'Granted' : 'Denied',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isAllowed ? Colors.green.shade700 : Colors.red.shade700,
        ),
      ),
    );
  }

  Widget _buildScopeReadOnlyBadge(BuildContext context, Scope currentScope) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary(context).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        currentScope.label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primary(context),
        ),
      ),
    );
  }
}
