import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppFloatingActionButtonTheme {
  AppFloatingActionButtonTheme._();

  static FloatingActionButtonThemeData build(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return const FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lg),
      iconSize: AppIconSize.md,
      elevation: 6,
      focusElevation: 6,
      hoverElevation: 8,
      highlightElevation: 12,
    );
  }
}
