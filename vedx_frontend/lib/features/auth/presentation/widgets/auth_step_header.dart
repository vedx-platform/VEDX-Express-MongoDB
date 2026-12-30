import 'package:flutter/material.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/shared/components/text.dart';

/// Reusable header component for step-by-step flows in auth pages.
class AuthStepHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const AuthStepHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton = false,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        top: AppSpacing.lg,
        bottom: AppSpacing.lg,
        left: showBackButton ? 0 : AppSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showBackButton) ...[
            IconButton(
              onPressed: onBackPressed,
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Go back',
            ),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.titleLarge(title, fontWeight: FontWeight.bold),
                if (subtitle != null && subtitle!.isNotEmpty)
                  AppText.bodyMedium(
                    subtitle!,
                    color: AppColors.onSurfaceVariant(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    fontSize: 13,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
