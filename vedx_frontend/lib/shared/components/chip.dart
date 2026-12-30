import 'package:flutter/material.dart';

enum AppChipVariant { filled, outline, soft }

enum AppChipSize { large, medium, small }

class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    this.variant,
    this.size = AppChipSize.medium,
    this.color,
    this.isPill = true,
    this.padding,
    this.textSize,
    this.leading,
    this.trailing,
    this.onTap,
    this.showClose = false,
    this.onClose,
  });

  final String label;
  final AppChipVariant? variant;
  final AppChipSize size;
  final Color? color;
  final bool isPill;
  final EdgeInsetsGeometry? padding;
  final double? textSize;
  final IconData? leading;
  final IconData? trailing;
  final VoidCallback? onTap;
  final bool showClose;
  final VoidCallback? onClose;

  EdgeInsets get _defaultPadding => switch (size) {
    AppChipSize.large => EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    AppChipSize.medium => EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    AppChipSize.small => EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  };

  EdgeInsets get _defaultLabelPadding => switch (size) {
    AppChipSize.large => const EdgeInsets.symmetric(horizontal: 2),
    AppChipSize.medium => const EdgeInsets.symmetric(horizontal: 2),
    AppChipSize.small => const EdgeInsets.symmetric(horizontal: 1),
  };

  double get _defaultTextSize => switch (size) {
    AppChipSize.large => 12,
    AppChipSize.medium => 11,
    AppChipSize.small => 10,
  };

  double get _iconSize => switch (size) {
    AppChipSize.large => 16,
    AppChipSize.medium => 14,
    AppChipSize.small => 12,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Resolve styling strictly according to the AppInputTheme / ChipTheme defaults
    // unless explicit variant/color is provided.
    final isExplicitCustom = variant != null || color != null;

    Color resolvedBg;
    Color resolvedLabelColor;
    BorderSide resolvedSide;

    if (isExplicitCustom) {
      final activeColor = color ?? theme.colorScheme.primary;
      final activeVariant = variant ?? AppChipVariant.soft;

      switch (activeVariant) {
        case AppChipVariant.filled:
          resolvedBg = activeColor;
          resolvedLabelColor = theme.colorScheme.onPrimary;
          resolvedSide = BorderSide.none;
          break;
        case AppChipVariant.outline:
          resolvedBg = Color.alphaBlend(
            activeColor.withValues(alpha: 0.05),
            theme.colorScheme.surface,
          );
          resolvedLabelColor = activeColor;
          resolvedSide = BorderSide(
            color: activeColor.withValues(alpha: 0.4),
            width: 1,
          );
          break;
        case AppChipVariant.soft:
          resolvedBg = Color.alphaBlend(
            activeColor.withValues(alpha: 0.1),
            theme.colorScheme.surface,
          );
          resolvedLabelColor = activeColor;
          resolvedSide = BorderSide.none;
          break;
      }
    } else {
      // Fallback directly to the ChipThemeData values to keep component themes as single source of truth
      final chipTheme = theme.chipTheme;
      resolvedBg =
          chipTheme.backgroundColor ?? theme.colorScheme.primaryContainer;
      resolvedSide = chipTheme.side ?? BorderSide.none;
      resolvedLabelColor =
          chipTheme.labelStyle?.color ?? theme.colorScheme.onPrimaryContainer;
    }

    final visualBorderRadius = BorderRadius.circular(isPill ? 999 : 8);

    BoxBorder? visualBorder;
    if (resolvedSide != BorderSide.none) {
      visualBorder = Border.fromBorderSide(resolvedSide);
    }

    final labelStyle =
        (theme.chipTheme.labelStyle ?? theme.textTheme.labelMedium)?.copyWith(
          fontSize: textSize ?? _defaultTextSize,
          color: resolvedLabelColor,
          fontWeight: FontWeight.w700,
        );

    Widget chip = Container(
      padding: padding ?? _defaultPadding,
      decoration: BoxDecoration(
        color: resolvedBg,
        border: visualBorder,
        borderRadius: visualBorderRadius,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (leading != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(leading, size: _iconSize, color: resolvedLabelColor),
            ),
          Padding(
            padding: _defaultLabelPadding,
            child: Text(label, style: labelStyle),
          ),
          if (trailing != null)
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Icon(trailing, size: _iconSize, color: resolvedLabelColor),
            ),
          if (showClose)
            GestureDetector(
              onTap: onClose,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.close_rounded,
                  size: _iconSize * 0.9,
                  color: resolvedLabelColor,
                ),
              ),
            ),
        ],
      ),
    );

    if (onTap != null) {
      chip = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: chip,
      );
    }

    return chip;
  }
}
