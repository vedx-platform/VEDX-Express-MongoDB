import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';

final class AppIconTheme {
  AppIconTheme._();

  static IconThemeData build(ColorScheme colors, TextTheme textTheme) {
    return IconThemeData(size: AppIconSize.md, color: colors.onSurface);
  }
}
