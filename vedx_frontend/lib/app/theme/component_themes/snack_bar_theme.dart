import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppSnackBarTheme {
  AppSnackBarTheme._();

  static SnackBarThemeData build(ColorScheme colors, TextTheme textTheme) {
    return SnackBarThemeData(
      backgroundColor: colors.inverseSurface,
      actionTextColor: colors.inversePrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onInverseSurface,
      ),
      behavior: SnackBarBehavior.floating,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
      elevation: 4,
    );
  }
}
