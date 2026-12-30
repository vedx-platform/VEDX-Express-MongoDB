// card.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    this.child,
    this.leading,
    this.title,
    this.subtitle,
    this.trailing,
    this.headerTitle,
    this.isExpandable = false,
    this.isExpanded = false,
    this.isTile = false,
    this.color,
    this.borderRadius,
    this.padding,
    this.headerPadding,
    this.margin,
    this.border,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.hasShadow = true,
    this.shadows,
    this.hasBorder = true,
    this.leadingColor,
    this.isLeadingCircular = false,
    this.onTap,
    this.onExpansionChanged,
  }) : assert(
         leading == null ||
             leading is Widget ||
             leading is String ||
             leading is IconData ||
             leading is File,
         'leading must be a Widget, String, IconData, File, or null',
       ),
       assert(
         title == null || title is String || title is Widget,
         'title must be a String, Widget, or null',
       ),
       assert(
         subtitle == null || subtitle is String || subtitle is Widget,
         'subtitle must be a String, Widget, or null',
       );

  final Widget? child;
  final dynamic leading;
  final dynamic title;
  final dynamic subtitle;
  final Widget? trailing;
  final String? headerTitle;
  final bool isExpandable;
  final bool isExpanded;
  final bool isTile;
  final Color? color;
  final BorderRadiusGeometry? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? headerPadding;
  final EdgeInsetsGeometry? margin;
  final Border? border;
  final double? width;
  final double? height;
  final Alignment alignment;
  final bool hasShadow;
  final List<BoxShadow>? shadows;
  final bool hasBorder;
  final Color? leadingColor;
  final bool isLeadingCircular;
  final VoidCallback? onTap;
  final VoidCallback? onExpansionChanged;

  bool get _hasHeader =>
      title != null || subtitle != null || headerTitle != null;

  bool get _shouldShowChild => child != null && (!isExpandable || isExpanded);

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDarkMode(context);
    final effectiveRadius = borderRadius ?? AppRadius.md;
    final resolvedRadius = effectiveRadius.resolve(Directionality.of(context));

    // GlassContainer handles dark → glass, light → solid.
    // In light mode we still want AppCard's own border/shadow/color defaults,
    // so we pass them through explicitly.
    if (isDark) {
      return GlassContainer(
        borderRadius: resolvedRadius,
        margin:
            margin ??
            EdgeInsets.only(bottom: isTile ? AppSpacing.md : AppSpacing.lg),
        width: width,
        height: height,
        hasBorder: hasBorder,
        hasShadow: hasShadow,
        shadows: shadows,
        tint: color,
        onTap: onTap,
        child: _buildCardContent(context),
      );
    }

    // Light mode: solid card via GlassContainer's solid path.
    return GlassContainer(
      borderRadius: resolvedRadius,
      margin:
          margin ??
          EdgeInsets.only(bottom: isTile ? AppSpacing.md : AppSpacing.lg),
      width: width,
      height: height,
      hasBorder: hasBorder,
      hasShadow: hasShadow,
      shadows: shadows,
      alwaysGlass: false, // forces solid path in light mode
      onTap: onTap,
      child: _buildCardContent(context),
    );
  }

  Widget _buildCardContent(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Container(
        alignment: alignment,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_hasHeader) _buildHeader(context),
            if (_hasHeader && _shouldShowChild) _buildDivider(context),
            if (_shouldShowChild) _buildChild(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding:
          headerPadding ??
          EdgeInsets.all((headerTitle != null) ? AppSpacing.lg : AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (headerTitle != null) _buildHeadingText(context),
          _buildHeaderContent(context),
        ],
      ),
    );
  }

  Widget _buildHeadingText(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Align(
        alignment: Alignment.centerLeft,
        child: AppText.titleMedium(
          headerTitle!,
          textAlign: TextAlign.left,
          color: AppColors.onSurfaceVariant(context),
        ),
      ),
    );
  }

  Widget _buildHeaderContent(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leading != null) _buildLeading(context),
        Expanded(child: _buildTitleSubtitle(context)),
        ?trailing,
        if (isExpandable) _buildExpandIcon(context),
      ],
    );
  }

  Widget _buildLeading(BuildContext context) {
    final l = leading;
    if (l == null) return const SizedBox.shrink();

    final Widget leadingWidget = l is Widget
        ? l
        : AppAvatar(
            source: l,
            isCircular: isLeadingCircular,
            color: leadingColor,
            size: leading is IconData ? AppAvatarSize.sm : AppAvatarSize.md,
          );

    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.md),
      child: leadingWidget,
    );
  }

  Widget _buildTitleSubtitle(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) _buildTitle(context),
        if (subtitle != null) _buildSubtitle(context),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    final t = title;
    if (t is Widget) return t;
    if (t is String) {
      if (t.isEmpty) return const SizedBox.shrink();
      final defaultStyle = isTile
          ? AppTextStyles.labelLarge(
              context,
            )?.copyWith(fontWeight: FontWeight.bold)
          : AppTextStyles.titleMedium(context);

      return Padding(
        padding: EdgeInsets.only(bottom: subtitle != null ? AppSpacing.xxs : 0),
        child: Text(
          t,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: defaultStyle,
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildSubtitle(BuildContext context) {
    final s = subtitle;
    if (s is Widget) return s;
    if (s is String) {
      if (s.isEmpty) return const SizedBox.shrink();
      final defaultStyle = isTile
          ? AppTextStyles.bodySmall(
              context,
            )?.copyWith(color: AppColors.onSurfaceVariant(context))
          : AppTextStyles.labelMedium(
              context,
            )?.copyWith(color: AppColors.onSurfaceVariant(context));

      return Text(
        s,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: defaultStyle,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildExpandIcon(BuildContext context) {
    return IconButton(
      onPressed: onExpansionChanged,
      icon: Icon(
        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
        color: AppColors.primary(context),
      ),
    );
  }

  Widget _buildChild() {
    return Padding(
      padding: padding ?? EdgeInsets.all(AppSpacing.lg),
      child: child,
    );
  }

  Widget _buildDivider(BuildContext context) {
    return Divider(height: 1, color: AppColors.outlineVariant(context));
  }
}
