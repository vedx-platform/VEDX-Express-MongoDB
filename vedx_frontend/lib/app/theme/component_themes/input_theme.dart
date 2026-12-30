import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';

final class AppInputTheme {
  AppInputTheme._();

  static InputDecorationTheme build(ColorScheme colors, TextTheme textTheme) {
    return InputDecorationTheme(
      filled: true,
      isDense: true,

      fillColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.brightness == Brightness.light
              ? AppColors.lightInputFillDisabled
              : AppColors.darkInputFillDisabled;
        }

        return colors.surfaceContainerHigh;
      }),

      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

      border: const OutlineInputBorder(borderRadius: AppRadius.md),

      enabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.md,
        borderSide: BorderSide(color: colors.outline, width: 1),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: AppRadius.md,
        borderSide: BorderSide(color: colors.primary, width: 2),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: AppRadius.md,
        borderSide: BorderSide(color: colors.error, width: 1),
      ),

      focusedErrorBorder: OutlineInputBorder(
        borderRadius: AppRadius.md,
        borderSide: BorderSide(color: colors.error, width: 2),
      ),

      disabledBorder: OutlineInputBorder(
        borderRadius: AppRadius.md,
        borderSide: BorderSide(
          color: colors.outlineVariant.withValues(alpha: 0.8),
          width: 1,
        ),
      ),

      labelStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant,
      ),

      floatingLabelStyle: WidgetStateTextStyle.resolveWith((states) {
        if (states.contains(WidgetState.error)) {
          return textTheme.bodyMedium!.copyWith(
            color: colors.error,
            fontWeight: FontWeight.w600,
          );
        }

        if (states.contains(WidgetState.focused)) {
          return textTheme.bodyMedium!.copyWith(
            color: colors.primary,
            fontWeight: FontWeight.w600,
          );
        }

        if (states.contains(WidgetState.disabled)) {
          return textTheme.bodyMedium!.copyWith(
            color: colors.onSurfaceVariant.withValues(alpha: 0.7),
          );
        }

        return textTheme.bodyMedium!.copyWith(color: colors.onSurfaceVariant);
      }),

      hintStyle: textTheme.bodyMedium?.copyWith(
        color: colors.onSurfaceVariant.withValues(alpha: 0.65),
      ),

      helperStyle: textTheme.bodySmall?.copyWith(
        color: colors.onSurfaceVariant,
      ),

      counterStyle: textTheme.bodySmall?.copyWith(
        color: colors.onSurfaceVariant,
      ),

      errorStyle: textTheme.bodySmall?.copyWith(color: colors.error),

      prefixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.onSurfaceVariant.withValues(alpha: 0.7);
        }

        if (states.contains(WidgetState.focused)) {
          return colors.primary;
        }

        return colors.onSurfaceVariant;
      }),

      suffixIconColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colors.onSurfaceVariant.withValues(alpha: 0.7);
        }

        if (states.contains(WidgetState.focused)) {
          return colors.primary;
        }

        return colors.onSurfaceVariant;
      }),

      prefixIconConstraints: const BoxConstraints(minHeight: 0),

      suffixIconConstraints: const BoxConstraints(minHeight: 0),
    );
  }
}
