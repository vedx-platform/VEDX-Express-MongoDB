import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppTextButtonTheme {
  AppTextButtonTheme._();

  static TextButtonThemeData build(ColorScheme colors, TextTheme textTheme) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
        textStyle: textTheme.labelLarge,
      ),
    );
  }
}
