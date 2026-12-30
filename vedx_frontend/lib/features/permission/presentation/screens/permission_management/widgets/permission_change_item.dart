import 'package:flutter/material.dart';
import 'package:vedx_frontend/features/permission/data/models/permission_scope.dart';
import 'package:vedx_frontend/features/permission/presentation/screens/permission_management/permission_management_controller.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

/// Displays a single permission change in the confirmation bottom sheet.
/// Shows the permission name, target entity, and visual before→after diffs
/// for both status (enabled/disabled) and scope changes.
class PermissionChangeItem extends StatelessWidget {
  final PermissionChange change;

  const PermissionChangeItem({super.key, required this.change});

  @override
  Widget build(BuildContext context) {
    final p = change.permission;
    final isStateChanged = change.originalAllowed != change.currentAllowed;
    final isScopeChanged =
        change.currentAllowed && (change.originalScope != change.currentScope);
    final typeLabel = change.categoryLabel;
    final typeColor = switch (change.categoryLabel) {
      'Global' => Colors.blue,
      'Organization' => Colors.orange,
      _ => Colors.purple,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHighest(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                p.icon,
                size: 16,
                color: AppColors.onSurfaceVariant(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  p.label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  typeLabel,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: typeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Target: ${change.targetName}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.onSurfaceVariant(context),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 6),
          if (isStateChanged)
            Row(
              children: [
                Text('Status: ', style: Theme.of(context).textTheme.bodySmall),
                _buildStatusBadge(change.originalAllowed),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                _buildStatusBadge(change.currentAllowed),
                if (change.currentAllowed) ...[
                  const SizedBox(width: 8),
                  Text('Scope: ', style: Theme.of(context).textTheme.bodySmall),
                  _buildScopeBadge(context, change.currentScope),
                ],
              ],
            )
          else if (isScopeChanged)
            Row(
              children: [
                Text('Scope: ', style: Theme.of(context).textTheme.bodySmall),
                _buildScopeBadge(context, change.originalScope),
                const Icon(
                  Icons.arrow_forward_rounded,
                  size: 14,
                  color: Colors.grey,
                ),
                _buildScopeBadge(context, change.currentScope),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(bool allowed) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: allowed
            ? Colors.green.withValues(alpha: 0.1)
            : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        allowed ? 'Enabled' : 'Disabled',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: allowed ? Colors.green.shade700 : Colors.red.shade700,
        ),
      ),
    );
  }

  Widget _buildScopeBadge(BuildContext context, Scope scope) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary(context).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        scope.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppColors.primary(context),
        ),
      ),
    );
  }
}
