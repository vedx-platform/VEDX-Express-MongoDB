import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

class AppBannerCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String buttonText;
  final dynamic icon; // Can be String (SVG), Icon, or Widget
  final LinearGradient gradient;
  final VoidCallback onPressed;

  const AppBannerCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.buttonText,
    this.icon,
    required this.gradient,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final double iconSize = Get.width * 0.15;
    final Color textColor = AppColors.white;

    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        borderRadius: AppRadius.sm,
        gradient: gradient,
        boxShadow: AppShadows.sm,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            SizedBox(
              width: iconSize,
              height: iconSize,
              child: _buildIcon(icon),
            ),
            SizedBox(width: AppSpacing.md),
          ],
          Expanded(child: _buildTextSection(context, textColor)),
        ],
      ),
    );
  }

  /// Text section (Title, Subtitle, and Button)
  Widget _buildTextSection(BuildContext context, Color textColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.headlineSmall(title, color: textColor, height: 1.2),
        if (subtitle != null) ...[
          SizedBox(height: AppSpacing.xs),
          AppText.bodySmall(
            subtitle!,
            color: textColor.withValues(alpha: 0.85),
          ),
        ],
        SizedBox(height: AppSpacing.sm),
        _buildButton(context),
      ],
    );
  }

  /// Button section
  Widget _buildButton(BuildContext context) {
    return IntrinsicWidth(
      child: AppButton(
        onPressed: onPressed,
        variant: AppButtonVariant.outlined,
        label: buttonText,
        size: AppButtonSize.medium,
        color: gradient.colors.first,
      ),
    );
  }

  /// Icon builder - handles multiple icon types safely
  Widget _buildIcon(dynamic icon) {
    if (icon is String) {
      return SvgPicture.asset(
        icon,
        fit: BoxFit.contain,
        placeholderBuilder: (_) => const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    } else if (icon is IconData) {
      return Icon(icon, size: 40, color: Colors.white);
    } else if (icon is Widget) {
      return icon;
    } else {
      return const SizedBox.shrink();
    }
  }
}
