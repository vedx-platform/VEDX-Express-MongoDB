import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppElevatedButtonTheme {
  AppElevatedButtonTheme._();

  static ElevatedButtonThemeData build(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.md,
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
        textStyle: textTheme.labelLarge,
        elevation: 2,
      ),
    );
  }
}
