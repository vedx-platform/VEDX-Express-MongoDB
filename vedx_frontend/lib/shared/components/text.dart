import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:flutter/material.dart';

typedef AppTextStyleBuilder = TextStyle? Function(BuildContext);

class AppText extends StatelessWidget {
  final String text;
  final AppTextStyleBuilder _styleBuilder;

  final Color? color;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final double? fontSize;
  final double? height;
  final double? letterSpacing;
  final TextDecoration? decoration;

  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  const AppText(
    this.text, {
    super.key,
    required AppTextStyleBuilder styleBuilder,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = styleBuilder;

  // ================= Display =================

  const AppText.displayLarge(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.displayLarge;

  const AppText.displayMedium(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.displayMedium;

  const AppText.displaySmall(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.displaySmall;

  // ================= Headline =================

  const AppText.headlineLarge(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.headlineLarge;

  const AppText.headlineMedium(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.headlineMedium;

  const AppText.headlineSmall(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.headlineSmall;

  // ================= Title =================

  const AppText.titleLarge(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.titleLarge;

  const AppText.titleMedium(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.titleMedium;

  const AppText.titleSmall(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.titleSmall;

  // ================= Body =================

  const AppText.bodyLarge(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.bodyLarge;

  const AppText.bodyMedium(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.bodyMedium;

  const AppText.bodySmall(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.bodySmall;

  // ================= Label =================

  const AppText.labelLarge(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.labelLarge;

  const AppText.labelMedium(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.labelMedium;

  const AppText.labelSmall(
    this.text, {
    super.key,
    this.color,
    this.fontWeight,
    this.fontStyle,
    this.fontSize,
    this.height,
    this.letterSpacing,
    this.decoration,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  }) : _styleBuilder = AppTextStyles.labelSmall;

  @override
  Widget build(BuildContext context) {
    final style = _styleBuilder(context);

    return Text(
      text,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      style: style?.copyWith(
        color: color,
        fontWeight: fontWeight,
        fontStyle: fontStyle,
        fontSize: fontSize,
        height: height,
        letterSpacing: letterSpacing,
        decoration: decoration,
      ),
    );
  }
}
