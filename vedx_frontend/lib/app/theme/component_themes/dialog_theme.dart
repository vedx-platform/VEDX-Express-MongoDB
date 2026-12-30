import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppDialogTheme {
  AppDialogTheme._();

  static DialogThemeData build(ColorScheme colors, TextTheme textTheme) {
    return DialogThemeData(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.xl),
      elevation: 6,
      titleTextStyle: textTheme.headlineSmall?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: textTheme.bodyMedium,
    );
  }
}
