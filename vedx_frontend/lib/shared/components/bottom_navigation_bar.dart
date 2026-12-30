import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/durations.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

/// Item configuration for [AppBottomNavigationBar]
class AppBottomNavItem {
  final Widget? iconWidget;
  final IconData? icon;
  final Widget? activeIconWidget;
  final IconData? activeIcon;
  final String label;
  final String? badgeText;
  final bool showBadge;
  final Color? badgeColor;
  final String? tooltip;

  const AppBottomNavItem({
    required this.label,
    this.icon,
    this.iconWidget,
    this.activeIcon,
    this.activeIconWidget,
    this.badgeText,
    this.showBadge = false,
    this.badgeColor,
    this.tooltip,
  }) : assert(
         icon != null || iconWidget != null,
         'Either icon or iconWidget must be provided',
       );
}

/// Variant style for [AppBottomNavigationBar]
enum AppBottomNavBarStyle {
  /// Floating rounded bar elevated above the bottom edge
  floating,

  /// Grounded edge-to-edge standard bottom navigation bar
  grounded,
}

/// Custom VEDX Modern Bottom Navigation Bar component.
class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<AppBottomNavItem> items;
  final AppBottomNavBarStyle style;
  final bool showLabels;
  final Color? backgroundColor;
  final Color? selectedItemColor;
  final Color? unselectedItemColor;
  final Color? indicatorColor;
  final double? elevation;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;

  const AppBottomNavigationBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.style = AppBottomNavBarStyle.floating,
    this.showLabels = true,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
    this.indicatorColor,
    this.elevation,
    this.margin,
    this.padding,
  }) : assert(
         items.length >= 2,
         'Bottom navigation bar requires at least 2 items',
       );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final effectiveBgColor =
        backgroundColor ??
        (isDark ? AppColors.neutral900 : AppColors.neutral50);

    final effectiveSelectedColor =
        selectedItemColor ?? AppColors.primary(context);
    final effectiveUnselectedColor =
        unselectedItemColor ?? AppColors.onSurfaceVariant(context);
    final effectiveIndicatorColor =
        indicatorColor ??
        (isDark
            ? AppColors.primary900.withValues(alpha: 0.4)
            : AppColors.primary(context).withValues(alpha: 0.1));

    final isFloating = style == AppBottomNavBarStyle.floating;

    final barWidget = Material(
      color: Colors.transparent,
      child: Container(
        padding:
            padding ??
            EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: isFloating ? AppSpacing.xs : AppSpacing.xs,
            ),
        decoration: BoxDecoration(
          color: effectiveBgColor,
          borderRadius: isFloating ? AppRadius.xl : BorderRadius.zero,
          boxShadow: elevation != 0
              ? (isFloating ? AppShadows.lg : AppShadows.sm)
              : null,
          border: isFloating
              ? Border.all(
                  color: isDark ? AppColors.neutral800 : AppColors.neutral200,
                  width: 1,
                )
              : Border(
                  top: BorderSide(
                    color: isDark ? AppColors.neutral800 : AppColors.neutral200,
                    width: 1,
                  ),
                ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isSelected = index == currentIndex;

            return Expanded(
              child: _BottomNavItemTile(
                item: item,
                isSelected: isSelected,
                selectedColor: effectiveSelectedColor,
                unselectedColor: effectiveUnselectedColor,
                indicatorColor: effectiveIndicatorColor,
                showLabel: showLabels,
                onTap: () => onTap(index),
              ),
            );
          }),
        ),
      ),
    );

    if (isFloating) {
      return Padding(
        padding:
            margin ??
            EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: AppSpacing.sm,
              top: AppSpacing.xs,
            ),
        child: barWidget,
      );
    }

    return barWidget;
  }
}

class _BottomNavItemTile extends StatelessWidget {
  final AppBottomNavItem item;
  final bool isSelected;
  final Color selectedColor;
  final Color unselectedColor;
  final Color indicatorColor;
  final bool showLabel;
  final VoidCallback onTap;

  const _BottomNavItemTile({
    required this.item,
    required this.isSelected,
    required this.selectedColor,
    required this.unselectedColor,
    required this.indicatorColor,
    required this.showLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final currentColor = isSelected ? selectedColor : unselectedColor;

    Widget buildIcon() {
      if (isSelected) {
        if (item.activeIconWidget != null) return item.activeIconWidget!;
        if (item.activeIcon != null) {
          return Icon(
            item.activeIcon,
            color: currentColor,
            size: AppIconSize.md,
          );
        }
      }
      if (item.iconWidget != null) return item.iconWidget!;
      return Icon(item.icon, color: currentColor, size: AppIconSize.md);
    }

    final iconWidget = buildIcon();

    final badgeWidget =
        (item.showBadge ||
            (item.badgeText != null && item.badgeText!.isNotEmpty))
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              iconWidget,
              Positioned(
                top: -4,
                right: -8,
                child: Container(
                  padding: item.badgeText != null && item.badgeText!.isNotEmpty
                      ? const EdgeInsets.symmetric(horizontal: 5, vertical: 1)
                      : const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: item.badgeColor ?? AppColors.error(context),
                    borderRadius: BorderRadius.circular(AppRadius.fullValue),
                  ),
                  constraints: const BoxConstraints(minWidth: 8, minHeight: 8),
                  child: item.badgeText != null && item.badgeText!.isNotEmpty
                      ? Text(
                          item.badgeText!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                          textAlign: TextAlign.center,
                        )
                      : null,
                ),
              ),
            ],
          )
        : iconWidget;

    final content = Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: showLabel ? AppSpacing.xs : AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: isSelected ? indicatorColor : Colors.transparent,
        borderRadius: AppRadius.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: isSelected ? 1.1 : 1.0,
            duration: AppDurations.fast,
            child: badgeWidget,
          ),
          if (showLabel) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: currentColor,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ],
      ),
    );

    return Material(
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.lg,

        child: Tooltip(message: item.tooltip ?? item.label, child: content),
      ),
    );
  }
}
