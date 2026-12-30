import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppDividerTheme {
  AppDividerTheme._();

  static DividerThemeData build(ColorScheme colors, TextTheme textTheme) {
    return DividerThemeData(
      color: colors.outlineVariant,
      space: AppSpacing.md,
      thickness: 1.0,
    );
  }
}
