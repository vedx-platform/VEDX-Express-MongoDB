import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';

class AppDialog extends StatelessWidget {
  final String title;
  final String? content;
  final Widget? body;
  final IconData? icon;
  final Color? color;
  final String? confirmText;
  final String? cancelText;
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;
  final bool showCancelButton;
  final bool showConfirmButton;
  final EdgeInsets? contentPadding;
  final EdgeInsets? actionsPadding;

  const AppDialog({
    super.key,
    required this.title,
    this.content,
    this.body,
    this.icon,
    this.color,
    this.confirmText,
    this.cancelText,
    this.onConfirm,
    this.onCancel,
    this.showCancelButton = true,
    this.showConfirmButton = true,
    this.contentPadding,
    this.actionsPadding,
  });

  @override
  Widget build(BuildContext context) {
    return _buildDialog(context);
  }

  Widget _buildDialog(BuildContext context) {
    final theme = Theme.of(context);
    final c = color ?? theme.colorScheme.primary;

    return AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              CircleAvatar(
                radius: AppSpacing.xxl,
                backgroundColor: c.withValues(alpha: 0.15),
                child: Icon(icon, size: AppIconSize.lg, color: c),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            if (title.isNotEmpty == true)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.dialogTheme.titleTextStyle,
                ),
              ),
            if (content?.isNotEmpty == true)
              Text(
                content!,
                textAlign: TextAlign.center,
                style:
                    theme.dialogTheme.contentTextStyle ??
                    theme.textTheme.bodyMedium,
              ),
            if (body != null) ...[
              if (content?.isNotEmpty == true)
                const SizedBox(height: AppSpacing.lg),
              body!,
            ],
          ],
        ),
      ),
      actions: [
        Row(
          children: [
            if (showCancelButton) ...[
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.outlined,
                  label: cancelText ?? "Cancel",
                  onPressed: () {
                    onCancel?.call();
                    NavigationUtils.pop(context, false);
                  },
                ),
              ),
              if (showConfirmButton) const SizedBox(width: AppSpacing.md),
            ],
            if (showConfirmButton)
              Expanded(
                child: AppButton(
                  variant: AppButtonVariant.filled,
                  label: confirmText ?? "OK",
                  color: color,
                  onPressed: () {
                    onConfirm?.call();
                    NavigationUtils.pop(context, true);
                  },
                ),
              ),
          ],
        ),
      ],
      actionsPadding:
          actionsPadding ??
          const EdgeInsets.only(
            top: AppSpacing.xl,
            bottom: AppSpacing.lg,
            left: AppSpacing.lg,
            right: AppSpacing.lg,
          ),
      contentPadding:
          contentPadding ??
          const EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.xl,
          ),
    );
  }

  static Future<T?> show<T>({
    required BuildContext context,
    required AppDialog popup,
    bool barrierDismissible = true,
  }) async {
    return await showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => popup,
    );
  }

  static Future<bool?> showConfirm({
    required BuildContext context,
    required String title,
    String? content,
    Widget? body,
    String confirmText = "Yes",
    String cancelText = "No",
    IconData? icon,
    Color? color,
    bool barrierDismissible = true,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return show<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      popup: AppDialog(
        title: title,
        content: content,
        body: body,
        icon: icon ?? Icons.warning_rounded,
        color: color,
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  static Future<bool?> showDelete({
    required BuildContext context,
    required String title,
    String? content,
    String confirmText = "Delete",
    String cancelText = "Cancel",
    bool showCancelButton = true,
    bool showConfirmButton = true,
    Color? color,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return show<bool>(
      context: context,
      popup: AppDialog(
        title: title,
        content: content ?? "This action cannot be undone.",
        icon: Icons.delete_outline_rounded,
        color: color ?? AppColors.error(context),
        confirmText: confirmText,
        cancelText: cancelText,
        showCancelButton: showCancelButton,
        showConfirmButton: showConfirmButton,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  static Future<void> showSuccess({
    required BuildContext context,
    required String title,
    String? content,
    String buttonText = "OK",
    IconData icon = Icons.check_circle_rounded,
    VoidCallback? onConfirm,
    Color? color,
  }) {
    return show<void>(
      context: context,
      popup: AppDialog(
        title: title,
        content: content,
        icon: icon,
        color: color ?? AppColors.success(context),
        confirmText: buttonText,
        showCancelButton: false,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<void> showError({
    required BuildContext context,
    required String title,
    String? content,
    String buttonText = "OK",
    IconData icon = Icons.error_outline_rounded,
    VoidCallback? onConfirm,
  }) {
    return show<void>(
      context: context,
      popup: AppDialog(
        title: title,
        content: content,
        icon: icon,
        color: AppColors.error(context),
        confirmText: buttonText,
        showCancelButton: false,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<void> showWarning({
    required BuildContext context,
    required String title,
    String? content,
    String buttonText = "OK",
    IconData icon = Icons.warning_amber_rounded,
    VoidCallback? onConfirm,
  }) {
    return show<void>(
      context: context,
      popup: AppDialog(
        title: title,
        content: content,
        icon: icon,
        color: AppColors.warning(context),
        confirmText: buttonText,
        showCancelButton: false,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<void> showInfo({
    required BuildContext context,
    required String title,
    String? content,
    String buttonText = "OK",
    IconData icon = Icons.info_outline_rounded,
    VoidCallback? onConfirm,
  }) {
    return show<void>(
      context: context,
      popup: AppDialog(
        title: title,
        content: content,
        icon: icon,
        color: AppColors.info(context),
        confirmText: buttonText,
        showCancelButton: false,
        onConfirm: onConfirm,
      ),
    );
  }

  static Future<T?> showCustom<T>({
    required BuildContext context,
    String? title,
    Widget? body,
    String? content,
    String? confirmText,
    String? cancelText,
    IconData? icon,
    Color? color,
    bool showCancelButton = true,
    bool showConfirmButton = true,
    EdgeInsets? contentPadding,
    EdgeInsets? actionsPadding,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    bool barrierDismissible = true,
  }) {
    return show<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      popup: AppDialog(
        title: title ?? "",
        content: content,
        body: body,
        icon: icon,
        color: color,
        confirmText: confirmText ?? "Confirm",
        cancelText: cancelText ?? "Cancel",
        showCancelButton: showCancelButton,
        showConfirmButton: showConfirmButton,
        contentPadding: contentPadding,
        actionsPadding: actionsPadding,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  static Future<bool?> showDestructiveConfirm({
    required BuildContext context,
    required String title,
    String? content,
    String confirmText = "Confirm",
    String cancelText = "Cancel",
    IconData icon = Icons.warning_rounded,
    bool barrierDismissible = false,
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return show<bool>(
      context: context,
      barrierDismissible: barrierDismissible,
      popup: AppDialog(
        title: title,
        content: content,
        icon: icon,
        color: AppColors.error(context),
        confirmText: confirmText,
        cancelText: cancelText,
        onConfirm: onConfirm,
        onCancel: onCancel,
      ),
    );
  }

  static Future<bool?> showDiscardChanges({
    required BuildContext context,
    String content =
        "You have unsaved changes. Are you sure you want to discard them?",
    String confirmText = "Discard",
    String cancelText = "Cancel",
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
  }) {
    return showConfirm(
      context: context,
      title: "Discard Changes?",
      content: content,
      confirmText: confirmText,
      cancelText: cancelText,
      icon: Icons.close_rounded,
      onConfirm: onConfirm,
      onCancel: onCancel,
    );
  }
}
