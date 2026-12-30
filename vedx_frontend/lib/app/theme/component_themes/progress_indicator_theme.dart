import 'package:flutter/material.dart';

final class AppProgressIndicatorTheme {
  AppProgressIndicatorTheme._();

  static ProgressIndicatorThemeData build(
    ColorScheme colors,
    TextTheme textTheme,
  ) {
    return ProgressIndicatorThemeData(
      color: colors.primary,
      linearTrackColor: colors.surfaceContainerHighest,
      circularTrackColor: colors.surfaceContainerHighest,
      linearMinHeight: 4.0,
      strokeCap: StrokeCap.round,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
    );
  }
}
