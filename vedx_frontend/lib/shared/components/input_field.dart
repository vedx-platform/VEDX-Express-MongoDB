import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppInputField extends StatelessWidget {
  const AppInputField({
    super.key,
    this.label,
    this.isRequired = false,
    this.enabled = true,
    this.errorText,
    this.hasBottomMargin = true,
    required this.child,
  });

  final String? label;
  final bool isRequired;
  final bool enabled;
  final String? errorText;
  final bool hasBottomMargin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.labelMedium(
                  label!,
                  color: enabled
                      ? AppColors.onSurface(context)
                      : AppColors.onSurfaceVariant(
                          context,
                        ).withValues(alpha: 0.7),
                  fontWeight: FontWeight.w700,
                ),
                if (isRequired) ...[
                  const SizedBox(width: AppSpacing.xxs),
                  AppText.labelMedium(
                    "*",
                    color: enabled
                        ? AppColors.error(context)
                        : AppColors.error(context).withValues(alpha: 0.7),
                    fontWeight: FontWeight.bold,
                  ),
                ],
              ],
            ),
          ),
        child,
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
    );

    if (hasBottomMargin) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: content,
      );
    }

    return content;
  }
}

String? validateRequiredField(dynamic value, String labelText) {
  if (value == null) {
    return '$labelText is required';
  }
  if (value is String && value.trim().isEmpty) {
    return '$labelText is required';
  }
  if (value is Iterable && value.isEmpty) {
    return '$labelText is required';
  }
  return null;
}
