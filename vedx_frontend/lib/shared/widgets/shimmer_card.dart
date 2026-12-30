import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer/shimmer.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';

class AppShimmerCard extends StatelessWidget {
  final String? text;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final int quantity;

  const AppShimmerCard({
    super.key,
    this.text,
    this.height,
    this.padding,
    this.quantity = 1, // 👈 default = 1 (backward compatible)
  });

  @override
  Widget build(BuildContext context) {
    Color shimmerBase(BuildContext context) => AppColors.resolveColor(
      context,
      AppColors.neutral200,
      AppColors.neutral800,
    );
    Color shimmerHighlight(BuildContext context) => AppColors.resolveColor(
      context,
      AppColors.neutral50,
      AppColors.neutral600,
    );
    return Padding(
      padding: padding ?? EdgeInsets.zero,
      child: Shimmer.fromColors(
        baseColor: shimmerBase(context),
        highlightColor: shimmerHighlight(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(quantity, (index) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (text != null && index == 0) ...[
                  AppText.titleLarge(text!),
                  SizedBox(height: AppSpacing.sm),
                ],

                Container(
                  height: height ?? Get.width * 0.18,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppRadius.md,
                  ),
                  margin: EdgeInsets.only(bottom: AppSpacing.lg),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
