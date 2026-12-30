import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppSliderTheme {
  AppSliderTheme._();

  static SliderThemeData build(ColorScheme colors, TextTheme textTheme) {
    return SliderThemeData(
      trackHeight: 4.0,
      activeTrackColor: colors.primary,
      inactiveTrackColor: colors.surfaceContainerHighest,
      thumbColor: colors.primary,
      overlayColor: colors.primary.withValues(alpha: 0.12),
      valueIndicatorColor: colors.primary,
      valueIndicatorTextStyle: textTheme.labelSmall?.copyWith(
        color: colors.onPrimary,
      ),
      thumbShape: const RoundSliderThumbShape(
        enabledThumbRadius: AppSpacing.sm,
      ),
      overlayShape: const RoundSliderOverlayShape(overlayRadius: AppSpacing.xl),
    );
  }
}
