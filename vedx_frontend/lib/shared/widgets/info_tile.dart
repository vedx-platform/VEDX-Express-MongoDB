import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/url_launcher_utils.dart';

class AppInfoTile extends StatelessWidget {
  final String? label;
  final String? value;
  final Widget? widget;

  /// ✅ dynamic leading (IconData / Widget / image / svg / file / text)
  final dynamic leading;

  /// ✅ only one color parameter
  final Color? color;
  final Color? contentColor;

  final Widget? trailing;
  final VoidCallback? onTap;

  final bool hasBackground;
  final bool isHorizontal;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Border border;
  final bool hasShadow;
  final bool showCopyButton;
  final bool showEmailButton;
  final bool showPhoneButton;
  final bool showWebsiteButton;
  final bool showMapButton;

  /// Leading Style
  final bool isLeadingCircular;

  const AppInfoTile({
    super.key,
    this.label,
    this.value,
    this.widget,
    this.leading,
    this.color,
    this.contentColor,
    this.trailing,
    this.onTap,
    this.isHorizontal = true,
    this.hasBackground = false,
    this.padding,
    this.margin,
    this.border = const Border(),
    this.hasShadow = false,
    this.isLeadingCircular = false,
    this.showCopyButton = false,
    this.showEmailButton = false,
    this.showPhoneButton = false,
    this.showWebsiteButton = false,
    this.showMapButton = false,
  });

  Color _finalColor(BuildContext context) =>
      color ?? AppColors.primary(context);

  @override
  Widget build(BuildContext context) {
    final c = _finalColor(context);

    final labelWidget = label != null
        ? AppText.labelSmall(
            label!,
            fontSize: isHorizontal ? 11 : 11,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            fontWeight: FontWeight.w500,
          )
        : null;

    final valueWidget = value != null
        ? AppText.labelMedium(
            value!,
            fontWeight: FontWeight.w600,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            fontSize: 13,
          )
        : null;

    Widget? trailingWidget = trailing;
    if (trailingWidget == null) {
      final actions = <Widget>[];

      if (showCopyButton && value != null && value!.isNotEmpty) {
        actions.add(
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: value!));
            },
            child: Icon(
              Icons.copy_rounded,
              size: 18,
              color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
            ),
          ),
        );
      }

      if (showEmailButton && value != null && value!.isNotEmpty) {
        actions.add(
          GestureDetector(
            onTap: () => UrlLauncherUtils.launchEmail(value!),
            child: Icon(
              Icons.send_outlined,
              size: 18,
              color: AppColors.primary(context),
            ),
          ),
        );
      }

      if (showPhoneButton && value != null && value!.isNotEmpty) {
        actions.add(
          GestureDetector(
            onTap: () => UrlLauncherUtils.launchPhone(value!),
            child: Icon(
              Icons.phone_outlined,
              size: 18,
              color: AppColors.primary(context),
            ),
          ),
        );
      }

      if (showWebsiteButton && value != null && value!.isNotEmpty) {
        actions.add(
          GestureDetector(
            onTap: () => UrlLauncherUtils.launchBrowser(value!),
            child: Icon(
              Icons.open_in_new_outlined,
              size: 18,
              color: AppColors.primary(context),
            ),
          ),
        );
      }

      if (showMapButton && value != null && value!.isNotEmpty) {
        actions.add(
          GestureDetector(
            onTap: () => UrlLauncherUtils.launchMapsAddress(value!),
            child: Icon(
              Icons.map_outlined,
              size: 18,
              color: AppColors.primary(context),
            ),
          ),
        );
      }

      if (actions.isNotEmpty) {
        trailingWidget = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < actions.length; i++) ...[
              actions[i],
              if (i < actions.length - 1) const SizedBox(width: AppSpacing.sm),
            ],
          ],
        );
      }
    }

    return AppCard(
      onTap: onTap,
      margin:
          margin ?? EdgeInsets.only(bottom: isHorizontal ? AppSpacing.lg : 0),
      padding:
          padding ??
          EdgeInsets.all(
            isHorizontal
                ? hasBackground
                      ? AppSpacing.md
                      : 0
                : AppSpacing.lg,
          ),
      hasShadow: hasShadow,

      color: hasBackground ? c.withValues(alpha: 0.05) : Colors.transparent,

      border: isHorizontal
          ? border
          : Border.all(color: c.withValues(alpha: 0.2), width: 1),
      child: isHorizontal
          ? Row(
              children: [
                if (leading != null) _buildLeading(context, c),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ?labelWidget,
                      if (valueWidget != null) ...[
                        SizedBox(height: AppSpacing.xxs),
                        valueWidget,
                      ],
                      ?widget,
                    ],
                  ),
                ),
                if (trailingWidget != null) ...[
                  SizedBox(width: AppSpacing.md),
                  trailingWidget,
                ],
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) _buildLeading(context, c),
                if (leading != null) SizedBox(height: AppSpacing.sm),
                ?widget,
                ?valueWidget,
                ?labelWidget,
                if (trailingWidget != null) ...[
                  SizedBox(height: AppSpacing.sm),
                  trailingWidget,
                ],
              ],
            ),
    );
  }

  /* =========================================================
     LEADING (dynamic like AppCard)
  ========================================================= */

  Widget _buildLeading(BuildContext context, Color c) {
    const double size = 36.0;
    final icon = leading;
    final isImage = _isImage(icon);

    return Container(
      width: size,
      height: size,
      margin: isHorizontal ? EdgeInsets.only(right: AppSpacing.md) : null,
      padding: isImage ? EdgeInsets.zero : EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        shape: isLeadingCircular ? BoxShape.circle : BoxShape.rectangle,
        color: c.withValues(alpha: 0.08),
        borderRadius: isLeadingCircular ? null : AppRadius.md,
      ),
      child: _buildLeadingContent(icon, context, c),
    );
  }

  Widget _buildLeadingContent(dynamic icon, BuildContext context, Color c) {
    if (icon is Widget) return icon;

    if (icon is IconData) {
      return Icon(icon, color: c, size: 18);
    }

    if (icon is String && icon.endsWith('.svg')) {
      return SvgPicture.asset(icon, fit: BoxFit.contain);
    }

    if (icon is String && _isNetworkImage(icon)) {
      return _buildNetworkImage(icon, context, c);
    }

    if (icon is String && _isAssetImage(icon)) {
      return ClipRRect(
        borderRadius: AppRadius.sm,
        child: Image.asset(icon, fit: BoxFit.cover),
      );
    }

    if (icon is File) {
      return ClipRRect(
        borderRadius: AppRadius.sm,
        child: Image.file(icon, fit: BoxFit.cover),
      );
    }

    if (icon is String) {
      return Center(child: AppText.titleLarge(icon, color: c));
    }

    return Icon(
      Icons.image_not_supported_outlined,
      color: AppColors.onSurfaceVariant(context),
      size: 20,
    );
  }

  Widget _buildNetworkImage(String url, BuildContext context, Color c) {
    final image = CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      placeholder: (context, url) => Center(
        child: SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2.0, color: c),
        ),
      ),
      errorWidget: (context, url, error) => Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.onSurfaceVariant(context),
        size: 20,
      ),
    );

    return isLeadingCircular
        ? ClipOval(child: image)
        : ClipRRect(borderRadius: AppRadius.sm, child: image);
  }

  bool _isImage(dynamic icon) =>
      icon is File ||
      (icon is String &&
          (icon.endsWith('.svg') ||
              icon.endsWith('.png') ||
              icon.endsWith('.jpg') ||
              icon.endsWith('.jpeg') ||
              icon.endsWith('.webp') ||
              _isNetworkImage(icon)));

  bool _isNetworkImage(String s) =>
      s.startsWith('http://') || s.startsWith('https://');

  bool _isAssetImage(String s) =>
      s.endsWith('.png') ||
      s.endsWith('.jpg') ||
      s.endsWith('.jpeg') ||
      s.endsWith('.webp');
}
