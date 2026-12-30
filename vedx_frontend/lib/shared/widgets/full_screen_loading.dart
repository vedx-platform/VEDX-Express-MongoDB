import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/core/constants/asset_paths.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';

class AppFullScreenLoading {
  static final RxBool _isLoading = false.obs;

  static void show({
    String loadingText = 'Processing',
    required BuildContext context,
  }) async {
    if (_isLoading.value) return;

    _isLoading.value = true;

    await showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black45,
      builder: (context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {},
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final screen = MediaQuery.sizeOf(context);

                // ✅ Responsive dialog width
                final dialogWidth = (screen.width * 0.85).clamp(260.0, 380.0);

                // ✅ Responsive lottie size
                final lottieSize = (screen.width * 0.50).clamp(90.0, 140.0);

                // ✅ Responsive padding
                final horizontalPadding = (screen.width * 0.06).clamp(
                  16.0,
                  28.0,
                );
                final verticalPadding = (screen.height * 0.03).clamp(
                  16.0,
                  26.0,
                );

                return ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: dialogWidth),
                  child: Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
                    margin: EdgeInsets.all(AppSpacing.md),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: horizontalPadding,
                        vertical: verticalPadding,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Lottie.asset(
                            AppAssetPaths.loading,
                            width: lottieSize,
                            height: lottieSize,
                            fit: BoxFit.contain,
                          ),
                          SizedBox(height: AppSpacing.md),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppText.titleLarge(
                                loadingText,
                                color: AppColors.primary(context),
                              ),
                              const SizedBox(width: 4),
                              const AnimatedText("....."),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );

    _isLoading.value = false;
  }

  static void hide() {
    if (_isLoading.value) {
      final context = Get.overlayContext ?? NavigationUtils.globalContext;
      if (context != null) {
        NavigationUtils.pop(context);
      }
      _isLoading.value = false;
    }
  }
}

class AnimatedText extends StatefulWidget {
  final String text;
  final TextStyle? style;

  const AnimatedText(this.text, {super.key, this.style});

  @override
  State<AnimatedText> createState() => _AnimatedTextState();
}

class _AnimatedTextState extends State<AnimatedText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<int> _characterCount;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _characterCount = StepTween(
      begin: 0,
      end: widget.text.length,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ If style is null → use default
    final effectiveStyle =
        widget.style ??
        AppTextStyles.headlineLarge(
          context,
        )?.copyWith(color: AppColors.primary(context));

    return AnimatedBuilder(
      animation: _characterCount,
      builder: (context, child) {
        return AppText(
          widget.text.substring(0, _characterCount.value),
          styleBuilder: (context) => effectiveStyle,
        );
      },
    );
  }
}
