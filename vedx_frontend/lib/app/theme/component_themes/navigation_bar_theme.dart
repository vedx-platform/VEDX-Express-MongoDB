import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppNavigationBarTheme {
  AppNavigationBarTheme._();

  static NavigationBarThemeData build(ColorScheme colors, TextTheme textTheme) {
    return NavigationBarThemeData(
      height: 80.0,
      indicatorShape: const RoundedRectangleBorder(
        borderRadius: AppRadius.full,
      ),
      iconTheme: WidgetStateProperty.all(
        const IconThemeData(size: AppIconSize.md),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.primary,
          );
        }
        return textTheme.labelMedium?.copyWith(color: colors.onSurfaceVariant);
      }),
    );
  }
}
