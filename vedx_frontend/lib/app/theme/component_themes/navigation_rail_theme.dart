import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppNavigationRailTheme {
  AppNavigationRailTheme._();

  static NavigationRailThemeData build(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return NavigationRailThemeData(
      minWidth: 72.0,
      minExtendedWidth: 256.0,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: AppRadius.full,
      ),
      selectedIconTheme: IconThemeData(
        size: AppIconSize.md,
        color: colors.primary,
      ),
      unselectedIconTheme: IconThemeData(
        size: AppIconSize.md,
        color: colors.onSurfaceVariant,
      ),
      selectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        fontWeight: FontWeight.w600,
        color: colors.primary,
      ),
      unselectedLabelTextStyle: textTheme.labelMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),
    );
  }
}
