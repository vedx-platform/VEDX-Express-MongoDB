import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

class AppPopupMenuItem<T> extends PopupMenuItem<T> {
  final IconData? icon;
  final String label;
  final bool isDestructive;

  AppPopupMenuItem({
    super.key,
    required T super.value,
    required this.label,
    super.enabled = true,
    this.icon,
    this.isDestructive = false,
  }) : super(
         child: Builder(
           builder: (context) {
             final theme = Theme.of(context);
             final itemColor = isDestructive
                 ? AppColors.error(context)
                 : (enabled
                       ? AppColors.onSurface(context)
                       : theme.disabledColor);

             return Row(
               mainAxisSize: MainAxisSize.min,
               children: [
                 if (icon != null) ...[
                   Icon(
                     icon,
                     size: 20,
                     color: isDestructive
                         ? AppColors.error(context)
                         : (enabled
                               ? AppColors.onSurfaceVariant(context)
                               : theme.disabledColor),
                   ),
                   const SizedBox(width: AppSpacing.md),
                 ],
                 Expanded(
                   child: Text(
                     label,
                     style: TextStyle(
                       color: itemColor,
                       fontSize: 14,
                       fontWeight: FontWeight.w500,
                     ),
                   ),
                 ),
               ],
             );
           },
         ),
       );
}

class AppPopup<T> extends StatelessWidget {
  /// The trigger widget that opens the popup when tapped.
  final Widget child;

  /// Builder that returns the list of popup menu entries.
  final PopupMenuItemBuilder<T> itemBuilder;

  /// Callback when an item is selected.
  final PopupMenuItemSelected<T>? onSelected;

  /// Callback when the popup is dismissed without selection.
  final PopupMenuCanceled? onCanceled;

  /// The initially selected value.
  final T? initialValue;

  /// Whether the popup is enabled.
  final bool enabled;

  /// The position offset of the popup relative to the trigger.
  final Offset offset;

  /// Custom border radius of the popup card.
  final BorderRadius? borderRadius;

  /// Custom elevation of the popup card.
  final double elevation;

  /// Custom background color of the popup card.
  final Color? backgroundColor;

  /// Tooltip description for accessibility.
  final String? tooltip;

  const AppPopup({
    super.key,
    required this.child,
    required this.itemBuilder,
    this.onSelected,
    this.onCanceled,
    this.initialValue,
    this.enabled = true,
    this.offset = Offset.zero,
    this.borderRadius,
    this.elevation = 6.0,
    this.backgroundColor,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      offset: offset,
      elevation: elevation,
      enabled: enabled,
      initialValue: initialValue,
      tooltip: tooltip,
      color: backgroundColor ?? AppColors.surface(context),
      shape: RoundedRectangleBorder(
        borderRadius: borderRadius ?? AppRadius.md,
        side: BorderSide(
          color: AppColors.outlineVariant(context).withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      onSelected: onSelected,
      onCanceled: onCanceled,
      itemBuilder: itemBuilder,
      child: child,
    );
  }
}
