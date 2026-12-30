import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppFilledButtonTheme {
  AppFilledButtonTheme._();

  static FilledButtonThemeData build(ColorScheme colors, TextTheme textTheme) {
    return FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
        textStyle: textTheme.labelLarge,
      ),
    );
  }
}
