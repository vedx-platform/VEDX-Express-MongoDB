import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppBottomSheet extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final Widget child;
  final bool showCloseButton;
  final EdgeInsets? padding;
  final Widget? trailing;

  const AppBottomSheet({
    super.key,
    this.title,
    this.subtitle,
    required this.child,
    this.showCloseButton = true,
    this.padding,
    this.trailing,
  });

  /// Shows a native Material 3 modal bottom sheet.
  static Future<T?> show<T>({
    required BuildContext context,
    required Widget child,
    String? title,
    String? subtitle,
    bool showCloseButton = true,
    bool isScrollControlled = true,
    EdgeInsets? padding,
    Widget? trailing,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      enableDrag: true,
      showDragHandle: false,
      builder: (context) {
        return AppBottomSheet(
          title: title,
          subtitle: subtitle,
          showCloseButton: showCloseButton,
          padding: padding,
          trailing: trailing,
          child: child,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || showCloseButton || trailing != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title != null)
                        AppText.titleLarge(title!, fontWeight: FontWeight.w700),

                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        AppText.bodySmall(
                          subtitle!,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                ),

                ?trailing,

                if (showCloseButton)
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
              ],
            ),

            SizedBox(height: AppSpacing.lg),
          ],

          Flexible(fit: FlexFit.loose, child: child),
        ],
      ),
    );
  }
}
