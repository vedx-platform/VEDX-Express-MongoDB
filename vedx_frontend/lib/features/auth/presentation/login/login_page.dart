import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/auth/presentation/login/login_controller.dart';
import 'package:vedx_frontend/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/verify_otp.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controller = Get.find<LoginController>();

  /// Tracks the previous step to determine AnimatedSwitcher direction.
  /// Kept in State (not rebuilt in Obx) to avoid mutation during build.
  LoginStep _previousStep = LoginStep.phone;

  // ---------------------------------------------------------------------------
  // STEP ORDERING (used only for slide direction)
  // ---------------------------------------------------------------------------
  static int _orderOf(LoginStep step) {
    switch (step) {
      case LoginStep.phone:
        return 0;
      case LoginStep.verifyOtp:
        return 1;
      case LoginStep.accountSelect:
        return 2;
      case LoginStep.password:
        return 3;
    }
  }

  // ---------------------------------------------------------------------------
  // BACK NAVIGATION
  // ---------------------------------------------------------------------------
  void _goBack() {
    final current = controller.step.value;
    switch (current) {
      case LoginStep.password:
        controller.step.value = LoginStep.accountSelect;
      case LoginStep.accountSelect:
        controller.step.value = LoginStep.phone;
      case LoginStep.verifyOtp:
        controller.step.value = LoginStep.phone;
      case LoginStep.phone:
        NavigationUtils.pop(context);
    }
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return AuthLayout(onBack: _goBack, card: _buildCard(context));
  }

  // ---------------------------------------------------------------------------
  // CARD WRAPPER
  // ---------------------------------------------------------------------------
  Widget _buildCard(BuildContext context) {
    return AppCard(
      shadows: AppShadows.xl,
      borderRadius: AppRadius.xl,
      color: AppColors.surface(context),
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: EdgeInsets.zero,
      child: Obx(() {
        final currentStep = controller.step.value;
        final isForward = _orderOf(currentStep) >= _orderOf(_previousStep);

        // Update tracker AFTER computing direction, but outside build phase.
        if (currentStep != _previousStep) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _previousStep = currentStep;
          });
        }

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (child, animation) {
            final isEntering = child.key == ValueKey(currentStep);
            final beginOffset = isEntering
                ? Offset(isForward ? 1.0 : -1.0, 0.0)
                : Offset(isForward ? -1.0 : 1.0, 0.0);

            return SlideTransition(
              position: Tween<Offset>(
                begin: beginOffset,
                end: Offset.zero,
              ).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            );
          },
          child: _buildStepUI(context),
        );
      }),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP ROUTER
  // ---------------------------------------------------------------------------
  Widget _buildStepUI(BuildContext context) {
    switch (controller.step.value) {
      case LoginStep.phone:
        return _phoneStep(context);
      case LoginStep.verifyOtp:
        return _otpStep(context);
      case LoginStep.accountSelect:
        return _accountStep(context);
      case LoginStep.password:
        return _passwordStep(context);
    }
  }

  // ---------------------------------------------------------------------------
  // PHONE STEP
  // ---------------------------------------------------------------------------
  Widget _phoneStep(BuildContext context) {
    return Column(
      key: const ValueKey(LoginStep.phone),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AuthStepHeader(
          title: "Sign In",
          subtitle: "Enter your registered mobile number.",
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppTextField(
                label: 'Mobile Number',
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_android_rounded),
                controller: controller.phoneController,
                hintText: "e.g. 98765 43210",
                inputFormatters: [AppMasks.phone()],
              ),
              const SizedBox(height: AppSpacing.lg),
              Obx(
                () => AppButton(
                  label: 'Continue  →',
                  color: AppColors.primary(context),
                  onPressed: controller.isPhoneValid.value
                      ? controller.verifyPhone
                      : null,
                  isLoading: controller.isLoading.value,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AuthPromptRow(
                promptText: "New to VEDX? ",
                actionText: "Register",
                onTap: () => Get.toNamed(AppRoutes.auth.register),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // OTP STEP
  // ---------------------------------------------------------------------------
  Widget _otpStep(BuildContext context) {
    return Column(
      key: const ValueKey(LoginStep.verifyOtp),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthStepHeader(
          title: "Enter Verification Code",
          subtitle:
              "We've sent an OTP to ${controller.maskedPhoneNumber.value}",
          showBackButton: true,
          onBackPressed: _goBack,
        ),
        SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppVerifyOtpWidget(
            phoneNumber: controller.maskedPhoneNumber.value,
            resendDurationSeconds: controller.resendDurationSeconds.value,
            onVerified: controller.verifyRegistration,
            onResend: controller.resendRegistrationOTP,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // ACCOUNT STEP
  // ---------------------------------------------------------------------------
  Widget _accountStep(BuildContext context) {
    return Column(
      key: const ValueKey(LoginStep.accountSelect),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthStepHeader(
          title: "Select Account",
          subtitle: "Select an account to continue.",
          showBackButton: true,
          onBackPressed: _goBack,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              SizedBox(
                height: 280,
                child: Obx(
                  () => ListView.separated(
                    itemCount: controller.accounts.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _accountTile(context, controller.accounts[index]),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: "Next  →",
                color: AppColors.primary(context),
                onPressed: controller.selectedAccount.value != null
                    ? () => controller.step.value = LoginStep.password
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _accountTile(BuildContext context, dynamic account) {
    final isSelected = controller.selectedAccount.value == account;
    final primary = AppColors.primary(context);

    return Semantics(
      button: true,
      selected: isSelected,
      label: 'Account ${account.name}',
      child: GestureDetector(
        onTap: () => controller.selectAccount(account),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: isSelected
                ? primary.withValues(alpha: 0.08)
                : AppColors.surfaceContainerLow(context),
            borderRadius: AppRadius.md,
            border: Border.all(
              color: isSelected
                  ? primary
                  : AppColors.outline(context).withValues(alpha: 0.1),
            ),
          ),
          child: Row(
            children: [
              AppAvatar(
                source: account.avatarUrl,
                fallback: account.name.isNotEmpty ? account.name[0] : "",
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.titleSmall(
                      account.name,
                      fontWeight: FontWeight.bold,
                    ),
                    AppText.bodyMedium(
                      "@${account.username}",
                      color: AppColors.onSurfaceVariant(context),
                    ),
                  ],
                ),
              ),
              if (isSelected) Icon(Icons.check_circle_rounded, color: primary),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PASSWORD STEP
  // ---------------------------------------------------------------------------
  Widget _passwordStep(BuildContext context) {
    final acc = controller.selectedAccount.value;

    return Column(
      key: const ValueKey(LoginStep.password),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthStepHeader(
          title: "Enter Password",
          subtitle: "Enter password to sign in.",
          showBackButton: true,
          onBackPressed: _goBack,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              _SelectedAccountHero(account: acc),
              const SizedBox(height: AppSpacing.xxl),
              Obx(
                () => AppTextField(
                  label: "Password",
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  obscureText: controller.isPasswordHidden.value,
                  controller: controller.passwordController,
                  suffixIcon: Icon(
                    controller.isPasswordHidden.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onSuffixIconPressed: () =>
                      controller.isPasswordHidden.toggle(),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Semantics(
                  button: true,
                  label: 'Forgot password',
                  child: TextButton(
                    onPressed: () => Get.toNamed(AppRoutes.auth.forgotPassword),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: const Text("Forgot Password?"),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Obx(
                () => AppButton(
                  label: "Login",
                  shape: AppButtonShape.capsule,
                  color: AppColors.primary(context),
                  onPressed: controller.isPasswordValid.value
                      ? controller.login
                      : null,
                  isLoading: controller.isLoading.value,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// SELECTED ACCOUNT HERO
// -----------------------------------------------------------------------------
class _SelectedAccountHero extends StatelessWidget {
  final dynamic account;

  const _SelectedAccountHero({required this.account});

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final name = (account?.name as String?) ?? "";

    return Center(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: 0.1),
                  blurRadius: 30,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: AppAvatar(
              source: account?.avatarUrl,
              fallback: name.isNotEmpty ? name[0] : "",
              size: AppAvatarSize.xl,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppText.headlineSmall(name, fontWeight: FontWeight.bold),
          const SizedBox(height: AppSpacing.xs),
          AppText.labelMedium(
            "@${account?.username ?? ""}",
            color: AppColors.onSurfaceVariant(context),
          ),
        ],
      ),
    );
  }
}
