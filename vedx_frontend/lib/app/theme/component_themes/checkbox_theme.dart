import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppCheckboxTheme {
  AppCheckboxTheme._();

  static CheckboxThemeData build(ColorScheme colors, TextTheme textTheme) {
    return CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xs),
      visualDensity: VisualDensity.compact,
      fillColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.onSurface.withValues(alpha: 0.2);
        }
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return colors.surface;
      }),
      checkColor: WidgetStateProperty.all(colors.onPrimary),
    );
  }
}
