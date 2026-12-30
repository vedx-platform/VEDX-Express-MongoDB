import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppCardTheme {
  AppCardTheme._();

  static CardThemeData build(ColorScheme colors, TextTheme textTheme) {
    return const CardThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppRadius.lg),
      margin: EdgeInsets.all(AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      elevation: 0,
    );
  }
}
