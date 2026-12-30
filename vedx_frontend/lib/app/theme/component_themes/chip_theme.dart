import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

final class AppChipTheme {
  AppChipTheme._();

  static ChipThemeData build(ColorScheme colors, TextTheme textTheme) {
    return ChipThemeData(
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sm),
      padding: const EdgeInsets.all(AppSpacing.sm),
      labelPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      labelStyle: textTheme.labelMedium,
      secondaryLabelStyle: textTheme.labelMedium,
      iconTheme: const IconThemeData(size: AppIconSize.xs),
      side: BorderSide(color: colors.outlineVariant),
      showCheckmark: true,
    );
  }
}
