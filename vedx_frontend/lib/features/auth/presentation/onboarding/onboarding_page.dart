import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/auth/presentation/onboarding/onboarding_controller.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class OnboardingPage extends GetView<OnboardingController> {
  const OnboardingPage({super.key}); // Added Key? key

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // PageView for onboarding screens
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                onPageChanged: (index) => controller.currentPage.value = index,
                itemCount: controller.onboardingData.length,
                itemBuilder: (context, index) => OnboardingContent(
                  image: controller.onboardingData[index]["image"]!,
                  title: controller.onboardingData[index]["title"]!,
                  description: controller.onboardingData[index]["description"]!,
                ),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            // Smooth Page Indicator
            SmoothPageIndicator(
              controller: controller.pageController,
              count: controller.onboardingData.length,
              effect: WormEffect(
                dotHeight: 8,
                dotWidth: 8,
                activeDotColor: AppColors.primary(context),
                dotColor: AppColors.primary(context).withValues(alpha: 0.25),
              ),
            ),
            SizedBox(height: AppSpacing.lg),
            Obx(
              () => controller.currentPage.value != 5
                  ? Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xl,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: AppButton(
                              onPressed: () {
                                controller.pageController.jumpToPage(6);
                                const Duration(milliseconds: 400);
                                Curves.easeInOut;
                              },
                              label: 'Skip',
                              variant: AppButtonVariant.outlined,
                            ),
                          ),
                          SizedBox(width: AppSpacing.lg),
                          controller.currentPage.value <
                                  controller.onboardingData.length - 1
                              ? Expanded(
                                  child: AppButton(
                                    label: 'Next',
                                    onPressed: () {
                                      controller.nextPage();
                                    },
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ],
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingContent extends StatelessWidget {
  final String image, title, description;

  const OnboardingContent({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // SVG Image with responsive sizing
        SizedBox(
          height: title == "Get Started With Us!"
              ? MediaQuery.of(context).size.width * 0.8
              : MediaQuery.of(context).size.width * 1,
          width: Get.width,
          child: SvgPicture.asset(image, fit: BoxFit.contain),
        ),
        Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            children: [
              // Title
              AppText.headlineMedium(title, textAlign: TextAlign.center),
              SizedBox(height: AppSpacing.md),
              // Description
              AppText.bodyMedium(
                description,
                color: AppColors.onSurfaceVariant(context),
                textAlign: TextAlign.center,
              ),

              if (title == "Get Started With Us!")
                Padding(
                  padding: EdgeInsets.only(top: AppSpacing.xl),
                  child: Column(
                    children: [
                      // Login Button
                      AppButton(
                        onPressed: () => Get.toNamed(AppRoutes.auth.login),
                        label: "Login",
                      ),
                      SizedBox(height: AppSpacing.md),
                      // Register Button
                      AppButton(
                        onPressed: () {
                          Get.toNamed(AppRoutes.auth.register);
                        },
                        label: 'Create Account',
                        variant: AppButtonVariant.outlined,
                      ),
                      SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
