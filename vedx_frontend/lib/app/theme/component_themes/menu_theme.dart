import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppMenuTheme {
  AppMenuTheme._();

  static MenuThemeData build(ColorScheme colors, TextTheme textTheme) {
    return MenuThemeData(
      style: MenuStyle(
        shape: WidgetStateProperty.all(
          const RoundedRectangleBorder(borderRadius: AppRadius.md),
        ),
        elevation: WidgetStateProperty.all(3.0),
      ),
    );
  }
}
