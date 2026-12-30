import 'package:flutter/material.dart';

final class AppRadioTheme {
  AppRadioTheme._();

  static RadioThemeData build(ColorScheme colors, TextTheme textTheme) {
    return RadioThemeData(
      visualDensity: VisualDensity.compact,
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.surfaceContainerHighest.withValues(alpha: 0.5);
        }
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return colors.onSurfaceVariant;
      }),
    );
  }
}
