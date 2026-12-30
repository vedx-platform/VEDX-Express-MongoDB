import 'package:flutter/material.dart';

final class AppSwitchTheme {
  AppSwitchTheme._();

  static SwitchThemeData build(ColorScheme colors, TextTheme textTheme) {
    return SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.surfaceContainerHighest;
        }

        if (states.contains(WidgetState.selected)) {
          return colors.onPrimary;
        }

        return Colors.white;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.onSurface.withValues(alpha: 0.12);
        }

        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }

        return colors.surfaceContainerHigh;
      }),
      trackOutlineColor: WidgetStatePropertyAll(Colors.transparent),
      trackOutlineWidth: WidgetStatePropertyAll(0.0),
      padding: EdgeInsets.zero,
    );
  }
}
