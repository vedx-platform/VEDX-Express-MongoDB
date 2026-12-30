import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppListTileTheme {
  AppListTileTheme._();

  static ListTileThemeData build(ColorScheme colors, TextTheme textTheme) {
    return ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
      titleTextStyle: textTheme.titleMedium,
      subtitleTextStyle: textTheme.bodyMedium,
      leadingAndTrailingTextStyle: textTheme.bodyMedium,
    );
  }
}
