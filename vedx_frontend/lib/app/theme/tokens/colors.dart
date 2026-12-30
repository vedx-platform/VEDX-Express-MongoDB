// core/tokens/colors.dart
import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/base_colors.dart';

class AppColors {
  AppColors._();

  // ============================================================================
  // 1. PRIMARY SCALE (Blue Ribbon)
  // ============================================================================

  static const Color primary50 = Color(0xFFE0F5FE);
  static const Color primary100 = Color(0xFFCBE9FE);
  static const Color primary200 = Color(0xFF98CEFE);
  static const Color primary300 = Color(0xFF65B0FE);
  static const Color primary400 = Color(0xFF3F94FE);
  static const Color primary500 = Color(0xFF0067FE);
  static const Color primary600 = Color(0xFF004FDA);
  static const Color primary700 = Color(0xFF003BB6);
  static const Color primary800 = Color(0xFF002993);
  static const Color primary900 = Color(0xFF001D79);

  // ============================================================================
  // 2. NEUTRAL SCALE (Slate)
  // ============================================================================

  static const Color neutral50 = Color(0xFFF8FAFC);
  static const Color neutral100 = Color(0xFFF1F5F9);
  static const Color neutral200 = Color(0xFFE2E8F0);
  static const Color neutral300 = Color(0xFFCAD5E2);
  static const Color neutral400 = Color(0xFF90A1B9);
  static const Color neutral500 = Color(0xFF62748E);
  static const Color neutral600 = Color(0xFF45556C);
  static const Color neutral700 = Color(0xFF314158);
  static const Color neutral800 = Color(0xFF1D293D);
  static const Color neutral900 = Color(0xFF0F172B);

  // ============================================================================
  // 3. SEMANTIC COLORS
  // ============================================================================

  // ---- Error ----
  static const Color error50 = Color(0xFFFEF2F2);
  static const Color error100 = Color(0xFFFEE2E2);
  static const Color error200 = Color(0xFFFECACA);
  static const Color error300 = Color(0xFFFCA5A5);
  static const Color error400 = Color(0xFFF87171);
  static const Color error500 = Color(0xFFEF4444);
  static const Color error600 = Color(0xFFDC2626);
  static const Color error700 = Color(0xFFB91C1C);
  static const Color error800 = Color(0xFF991B1B);
  static const Color error900 = Color(0xFF7F1D1D);

  // ---- Warning ----
  static const Color warning50 = Color(0xFFFFF7ED);
  static const Color warning100 = Color(0xFFFFEDD5);
  static const Color warning200 = Color(0xFFFED7AA);
  static const Color warning300 = Color(0xFFFDBA74);
  static const Color warning400 = Color(0xFFFB923C);
  static const Color warning500 = Color(0xFFF97316);
  static const Color warning600 = Color(0xFFEA580C);
  static const Color warning700 = Color(0xFFC2410C);
  static const Color warning800 = Color(0xFF9A3412);
  static const Color warning900 = Color(0xFF7C2D12);

  // ---- Info ----
  static const Color info50 = Color(0xFFE0F5FE);
  static const Color info100 = Color(0xFFCBE9FE);
  static const Color info200 = Color(0xFF98CEFE);
  static const Color info300 = Color(0xFF65B0FE);
  static const Color info400 = Color(0xFF3F94FE);
  static const Color info500 = Color(0xFF0067FE);
  static const Color info600 = Color(0xFF004FDA);
  static const Color info700 = Color(0xFF003BB6);
  static const Color info800 = Color(0xFF002993);
  static const Color info900 = Color(0xFF001D79);

  // ---- Success ----
  static const Color success50 = Color(0xFFF0FDF4);
  static const Color success100 = Color(0xFFDCFCE7);
  static const Color success200 = Color(0xFFBBF7D0);
  static const Color success300 = Color(0xFF86EFAC);
  static const Color success400 = Color(0xFF4ADE80);
  static const Color success500 = Color(0xFF22C55E);
  static const Color success600 = Color(0xFF16A34A);
  static const Color success700 = Color(0xFF15803D);
  static const Color success800 = Color(0xFF166534);
  static const Color success900 = Color(0xFF14532D);

  // Success
  static const successLight = success500;
  static const onSuccessLight = white;
  static const successContainerLight = success100;
  static const onSuccessContainerLight = success900;

  static const successDark = success400;
  static const onSuccessDark = success900;
  static const successContainerDark = success900;
  static const onSuccessContainerDark = success200;

  // Warning
  static const warningLight = warning500;
  static const onWarningLight = white;
  static const warningContainerLight = warning100;
  static const onWarningContainerLight = warning900;

  static const warningDark = warning400;
  static const onWarningDark = warning900;
  static const warningContainerDark = warning900;
  static const onWarningContainerDark = warning200;

  // Error
  static const errorLight = error500;
  static const onErrorLight = white;
  static const errorContainerLight = error100;
  static const onErrorContainerLight = error900;

  static const errorDark = error400;
  static const onErrorDark = error900;
  static const errorContainerDark = error900;
  static const onErrorContainerDark = error200;

  // Info
  static const infoLight = info500;
  static const onInfoLight = white;
  static const infoContainerLight = info100;
  static const onInfoContainerLight = info900;

  static const infoDark = info400;
  static const onInfoDark = info900;
  static const infoContainerDark = info900;
  static const onInfoContainerDark = info200;

  // // Success
  // static const successLight = Colors.green;
  // static const onSuccessLight = white;
  // static const successContainerLight = success100;
  // static const onSuccessContainerLight = success900;
  //
  // static const successDark = Colors.green;
  // static const onSuccessDark = success900;
  // static const successContainerDark = success900;
  // static const onSuccessContainerDark = success200;
  //
  // // Warning
  // static const warningLight = Colors.orange;
  // static const onWarningLight = white;
  // static const warningContainerLight = warning100;
  // static const onWarningContainerLight = warning900;
  //
  // static const warningDark = Colors.orange;
  // static const onWarningDark = warning900;
  // static const warningContainerDark = warning900;
  // static const onWarningContainerDark = warning200;
  //
  // // Error
  // static const errorLight = Colors.red;
  // static const onErrorLight = white;
  // static const errorContainerLight = error100;
  // static const onErrorContainerLight = error900;
  //
  // static const errorDark = Colors.red;
  // static const onErrorDark = error900;
  // static const errorContainerDark = error900;
  // static const onErrorContainerDark = error200;
  //
  // // Info
  // static const infoLight = Colors.blue;
  // static const onInfoLight = white;
  // static const infoContainerLight = info100;
  // static const onInfoContainerLight = info900;
  //
  // static const infoDark = Colors.blue;
  // static const onInfoDark = info900;
  // static const infoContainerDark = info900;
  // static const onInfoContainerDark = info200;

  // ============================================================================
  // 4. BASIC COLORS
  // ============================================================================

  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color transparent = Color(0x00000000);

  // ============================================================================
  // 5. THEME-AWARE CORE COLORS
  // ============================================================================

  // 5.1 Primary
  // ------------------------------------------
  static Color primary(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  static Color onPrimary(BuildContext context) =>
      Theme.of(context).colorScheme.onPrimary;

  static Color primaryContainer(BuildContext context) =>
      Theme.of(context).colorScheme.primaryContainer;

  static Color onPrimaryContainer(BuildContext context) =>
      Theme.of(context).colorScheme.onPrimaryContainer;

  // 5.2 Surface
  // ------------------------------------------
  static Color surface(BuildContext context) =>
      Theme.of(context).colorScheme.surface;

  static Color onSurface(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color onSurfaceVariant(BuildContext context) =>
      Theme.of(context).colorScheme.onSurfaceVariant;

  // 5.3 Surface Container Hierarchy
  // ------------------------------------------
  // Use these for subtle background layering (elevation).
  static Color surfaceContainerLowest(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerLowest;

  static Color surfaceContainerLow(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerLow;

  static Color surfaceContainer(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainer;

  static Color surfaceContainerHigh(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHigh;

  static Color surfaceContainerHighest(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceContainerHighest;

  // 5.4 Outline & Boundaries
  // ------------------------------------------
  static Color outline(BuildContext context) =>
      Theme.of(context).colorScheme.outline;

  static Color outlineVariant(BuildContext context) =>
      Theme.of(context).colorScheme.outlineVariant;

  // 5.5 Shadow & Scrim
  // ------------------------------------------
  static Color shadow(BuildContext context) =>
      Theme.of(context).colorScheme.shadow;

  static Color scrim(BuildContext context) =>
      Theme.of(context).colorScheme.scrim;

  // 5.6 Inverse (for dark mode compatibility)
  // ------------------------------------------
  static Color inverseSurface(BuildContext context) =>
      Theme.of(context).colorScheme.inverseSurface;

  static Color onInverseSurface(BuildContext context) =>
      Theme.of(context).colorScheme.onInverseSurface;

  static Color inversePrimary(BuildContext context) =>
      Theme.of(context).colorScheme.inversePrimary;

  // 5.7 Surface Tint
  // ------------------------------------------
  static Color surfaceTint(BuildContext context) =>
      Theme.of(context).colorScheme.surfaceTint;

  // ============================================================================
  // 6. THEME-AWARE SEMANTIC COLORS
  // ============================================================================
  static Color success(BuildContext context) =>
      resolveColor(context, successLight, successDark);

  static Color error(BuildContext context) =>
      resolveColor(context, errorLight, errorDark);

  static Color warning(BuildContext context) =>
      resolveColor(context, warningLight, warningDark);

  static Color info(BuildContext context) =>
      resolveColor(context, infoLight, infoDark);

  // ============================================================================
  // 7. DISABLED STATE COLORS
  // ============================================================================

  static Color disabledForeground(BuildContext context) => Theme.of(
    context,
  ).colorScheme.onSurface.withValues(alpha: 0.38); // ~38% opacity

  static Color disabledBackground(BuildContext context) => Theme.of(
    context,
  ).colorScheme.onSurface.withValues(alpha: 0.12); // ~12% opacity

  // ============================================================================
  // 8. INPUT COLORS
  // ============================================================================

  static const lightInputFill = Color(0xFFF1F6FF);
  static const lightInputFillDisabled = Color(0xFFE7EEFC);

  static const darkInputFill = Color(0xFF111D31);
  static const darkInputFillDisabled = Color(0xFF1A2740);

  static Color inputFill(BuildContext context) =>
      resolveColor(context, lightInputFill, darkInputFill);

  static Color inputFillDisabled(BuildContext context) =>
      resolveColor(context, lightInputFillDisabled, darkInputFillDisabled);

  // ============================================================================
  // 9. UTILITY METHODS
  // ============================================================================

  static Color resolveColor(BuildContext context, Color light, Color dark) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return isDark ? dark : light;
  }

  static bool isDarkMode(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  // ============================================================================
  // 10. PALETTE ACCENTS & SHADES FROM BASE COLORS
  // ============================================================================

  static Color red(BuildContext context) => BaseColors.red(context);
  static Color orange(BuildContext context) => BaseColors.orange(context);
  static Color amber(BuildContext context) => BaseColors.amber(context);
  static Color yellow(BuildContext context) => BaseColors.yellow(context);
  static Color lime(BuildContext context) => BaseColors.lime(context);
  static Color green(BuildContext context) => BaseColors.green(context);
  static Color emerald(BuildContext context) => BaseColors.emerald(context);
  static Color teal(BuildContext context) => BaseColors.teal(context);
  static Color cyan(BuildContext context) => BaseColors.cyan(context);
  static Color sky(BuildContext context) => BaseColors.sky(context);
  static Color blue(BuildContext context) => BaseColors.blue(context);
  static Color indigo(BuildContext context) => BaseColors.indigo(context);
  static Color violet(BuildContext context) => BaseColors.violet(context);
  static Color purple(BuildContext context) => BaseColors.purple(context);
  static Color fuchsia(BuildContext context) => BaseColors.fuchsia(context);
  static Color pink(BuildContext context) => BaseColors.pink(context);
  static Color rose(BuildContext context) => BaseColors.rose(context);
  static Color slate(BuildContext context) => BaseColors.slate(context);
  static Color gray(BuildContext context) => BaseColors.gray(context);
  static Color zinc(BuildContext context) => BaseColors.zinc(context);
  static Color stone(BuildContext context) => BaseColors.stone(context);
  static Color taupe(BuildContext context) => BaseColors.taupe(context);
  static Color mauve(BuildContext context) => BaseColors.mauve(context);
  static Color mist(BuildContext context) => BaseColors.mist(context);
  static Color olive(BuildContext context) => BaseColors.olive(context);
}
