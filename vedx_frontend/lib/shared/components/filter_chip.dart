import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.hasValue,
    this.enabled = true,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final bool hasValue;
  final bool enabled;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    Color getBackgroundColor() {
      if (!enabled) {
        return AppColors.inputFillDisabled(context);
      }
      return hasValue
          ? AppColors.primary(context).withValues(alpha: 0.10)
          : AppColors.surface(context);
    }

    Color getBorderColor() {
      if (!enabled) {
        return AppColors.outlineVariant(context).withValues(alpha: 0.8);
      }
      return hasValue ? AppColors.primary(context) : AppColors.outline(context);
    }

    Color getTextColor() {
      if (!enabled) {
        return hasValue
            ? AppColors.onSurface(context).withValues(alpha: 0.75)
            : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7);
      }
      return hasValue
          ? AppColors.onSurface(context)
          : AppColors.onSurfaceVariant(context);
    }

    Color getIconColor() {
      if (!enabled) {
        return AppColors.onSurfaceVariant(context).withValues(alpha: 0.7);
      }
      return hasValue
          ? AppColors.primary(context)
          : AppColors.onSurfaceVariant(context);
    }

    return IgnorePointer(
      ignoring: !enabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: enabled ? onTap : null,
            borderRadius: AppRadius.md,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: getBackgroundColor(),
                border: Border.all(color: getBorderColor()),
                borderRadius: AppRadius.md,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText.labelLarge(
                    label,
                    color: getTextColor(),
                    fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    !enabled
                        ? Icons.lock_outline_rounded
                        : Icons.arrow_drop_down,
                    size: !enabled ? 16 : AppIconSize.sm,
                    color: getIconColor(),
                  ),
                ],
              ),
            ),
          ),
          if (errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(
                errorText!,
                style: AppTextStyles.bodySmall(
                  context,
                )?.copyWith(color: AppColors.error(context)),
              ),
            ),
        ],
      ),
    );
  }
}
