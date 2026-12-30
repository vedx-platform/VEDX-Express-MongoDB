import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/core/constants/asset_paths.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AppStateView extends StatelessWidget {
  final AppStateViewType type;

  final String title;
  final String subtitle;

  final TextStyle? titleStyle;
  final TextStyle? descriptionStyle;

  final double svgSize;

  /// ♻️ Optional action (Retry / Refresh / Add button)
  final Widget? action;

  const AppStateView({
    super.key,
    this.type = AppStateViewType.noData,
    this.title = '',
    this.subtitle = '',
    this.titleStyle,
    this.descriptionStyle,
    this.svgSize = 200.0,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedTitle = title.isNotEmpty ? title : type.title;
    final resolvedDescription = subtitle.isNotEmpty
        ? subtitle
        : type.description;

    return Padding(
      padding: EdgeInsets.all(AppSpacing.md),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            /// Illustration
            SvgPicture.asset(type.assetPath, width: svgSize, height: svgSize),

            SizedBox(height: AppSpacing.md),

            /// Title
            AppText(
              resolvedTitle,
              styleBuilder: (context) =>
                  titleStyle ?? AppTextStyles.headlineSmall(context),
              textAlign: TextAlign.center,
              fontWeight: FontWeight.w700,
            ),

            SizedBox(height: AppSpacing.xs),

            /// Description
            AppText(
              resolvedDescription,
              styleBuilder: (context) =>
                  descriptionStyle ?? AppTextStyles.bodyMedium(context),
              textAlign: TextAlign.center,
              color: AppColors.onSurfaceVariant(context),
            ),

            /// ♻️ Action button (optional)
            if (action != null) ...[SizedBox(height: AppSpacing.xxl), action!],
          ],
        ),
      ),
    );
  }
}

enum AppStateViewType {
  noData(
    AppAssetPaths.emptyState,
    'No data available',
    'There is nothing to show here right now.',
  ),

  noPermission(
    AppAssetPaths.error,
    'Access denied',
    'You do not have permission to access this section.',
  ),

  noInternet(
    AppAssetPaths.noInternet,
    'No internet connection',
    'Please check your network and try again.',
  ),

  error(
    AppAssetPaths.error,
    'Something went wrong',
    'An unexpected error occurred. Please try again later.',
  ),

  emptyCart(
    AppAssetPaths.emptyState,
    'Your cart is empty',
    'Add some items to your cart to continue.',
  );

  final String assetPath;
  final String title;
  final String description;

  const AppStateViewType(this.assetPath, this.title, this.description);
}
