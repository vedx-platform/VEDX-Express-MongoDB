import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppDialogMenuTheme {
  AppDialogMenuTheme._();

  static PopupMenuThemeData build(ColorScheme colors, TextTheme textTheme) {
    return PopupMenuThemeData(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
      elevation: 3.0,
      textStyle: textTheme.bodyLarge,
    );
  }
}
