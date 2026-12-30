import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

class AppColorScheme {
  AppColorScheme._();

  static ColorScheme light({Color? primaryColor}) {
    final primary = primaryColor ?? AppColors.primary500;
    final onPrimary = _contrastOn(primary);

    return ColorScheme(
      brightness: Brightness.light,

      // Primary
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: const Color(0xFFDCE8FF),
      onPrimaryContainer: const Color(0xFF001A43),

      // Secondary
      secondary: const Color(0xFF4F7DF3),
      onSecondary: Colors.white,
      secondaryContainer: const Color(0xFFE6EEFF),
      onSecondaryContainer: const Color(0xFF1E3A8A),

      // Tertiary
      tertiary: const Color(0xFF0891B2),
      onTertiary: Colors.white,
      tertiaryContainer: const Color(0xFFCFFAFE),
      onTertiaryContainer: const Color(0xFF164E63),

      // Error
      error: AppColors.errorLight,
      onError: Colors.white,
      errorContainer: const Color(0xFFFEF2F2),
      onErrorContainer: const Color(0xFFB91C1C),

      // Blue-tinted surfaces
      surface: const Color(0xFFF8FAFF),
      onSurface: const Color(0xFF111827),

      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF5F8FF),
      surfaceContainer: const Color(0xFFEEF4FF),
      surfaceContainerHigh: const Color(0xFFE7EEFC),
      surfaceContainerHighest: const Color(0xFFDDE7FA),

      onSurfaceVariant: const Color(0xFF5B6475),

      outline: const Color(0xFFC5D4F5),
      outlineVariant: const Color(0xFFDCE5FA),

      shadow: Colors.black.withValues(alpha: 0.10),
      scrim: Colors.black.withValues(alpha: 0.50),

      inverseSurface: const Color(0xFF162033),
      onInverseSurface: const Color(0xFFF8FAFC),

      inversePrimary: const Color(0xFF93C5FD),

      surfaceTint: primary,
    );
  }

  static ColorScheme dark({Color? primaryColor}) {
    final primary = primaryColor ?? const Color(0xFF60A5FA);
    final onPrimary = _contrastOn(primary);

    return ColorScheme(
      brightness: Brightness.dark,

      // Primary
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: const Color(0xFF1D4ED8),
      onPrimaryContainer: const Color(0xFFDCE8FF),

      // Secondary
      secondary: const Color(0xFF8FB4FF),
      onSecondary: const Color(0xFF0B1E45),
      secondaryContainer: const Color(0xFF234A9A),
      onSecondaryContainer: const Color(0xFFE6EEFF),

      // Tertiary
      tertiary: const Color(0xFF67E8F9),
      onTertiary: const Color(0xFF083344),
      tertiaryContainer: const Color(0xFF155E75),
      onTertiaryContainer: const Color(0xFFCFFAFE),

      // Error
      error: AppColors.errorDark,
      onError: Colors.black,
      errorContainer: const Color(0xFF7F1D1D),
      onErrorContainer: const Color(0xFFFECACA),

      // Blue-tinted surfaces
      surface: const Color(0xFF050A14),
      onSurface: const Color(0xFFF8FAFC),

      surfaceContainerLowest: const Color(0xFF050A14),
      surfaceContainerLow: const Color(0xFF0F172A),
      surfaceContainer: const Color(0xFF16213A),
      surfaceContainerHigh: const Color(0xFF1E2B47),
      surfaceContainerHighest: const Color(0xFF273856),

      onSurfaceVariant: const Color(0xFFB8C4D9),

      outline: const Color(0xFF4A5D7C),
      outlineVariant: const Color(0xFF344763),

      shadow: Colors.black.withValues(alpha: 0.50),
      scrim: Colors.black.withValues(alpha: 0.60),

      inverseSurface: const Color(0xFFF8FAFC),
      onInverseSurface: const Color(0xFF111827),

      inversePrimary: const Color(0xFF2563EB),

      surfaceTint: primary,
    );
  }

  static Color _contrastOn(Color color) {
    return color.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }
}
