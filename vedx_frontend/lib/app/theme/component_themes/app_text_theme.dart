import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';

final class AppTextTheme {
  AppTextTheme._();

  static TextTheme light = _textTheme(
    AppColors.neutral900,
    AppColors.neutral600,
  );

  static TextTheme dark = _textTheme(AppColors.neutral50, AppColors.neutral400);

  static TextTheme _textTheme(Color primary, Color secondary) {
    return TextTheme(
      // ================= DISPLAY =================
      displayLarge: TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        height: 56 / 48,
        letterSpacing: -0.5,
        color: primary,
      ),

      displayMedium: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 48 / 40,
        letterSpacing: -0.5,
        color: primary,
      ),

      displaySmall: TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 40 / 32,
        color: primary,
      ),

      // ================= HEADLINE =================
      headlineLarge: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 36 / 28,
        color: primary,
      ),

      headlineMedium: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        color: primary,
      ),

      headlineSmall: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 28 / 20,
        color: primary,
      ),

      // ================= TITLE =================
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 28 / 18,
        color: primary,
      ),

      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16,
        color: primary,
      ),

      titleSmall: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        color: primary,
      ),

      // ================= BODY =================
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 24 / 16,
        color: primary,
      ),

      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: primary,
      ),

      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 18 / 12,
        color: secondary,
      ),

      // ================= LABEL =================
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 20 / 14,
        letterSpacing: 0.1,
        color: primary,
      ),

      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 16 / 12,
        letterSpacing: 0.2,
        color: primary,
      ),

      labelSmall: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 16 / 11,
        letterSpacing: 0.3,
        color: secondary,
      ),
    );
  }
}
