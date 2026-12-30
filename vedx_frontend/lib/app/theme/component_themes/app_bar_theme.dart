import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppAppBarTheme {
  AppAppBarTheme._();

  static AppBarTheme build(ColorScheme colors, TextTheme textTheme) {
    return AppBarTheme(
      centerTitle: false,
      titleSpacing: AppSpacing.lg,
      elevation: 0,
      scrolledUnderElevation: 2,
      backgroundColor: colors.surface,
      foregroundColor: colors.onSurface,
      iconTheme: const IconThemeData(size: AppIconSize.md),
      actionsIconTheme: const IconThemeData(size: AppIconSize.md),
      titleTextStyle: textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
    );
  }
}
