import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppSegmentedButtonTheme {
  AppSegmentedButtonTheme._();

  static SegmentedButtonThemeData build(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.md),
        textStyle: textTheme.labelMedium,
      ),
    );
  }
}
