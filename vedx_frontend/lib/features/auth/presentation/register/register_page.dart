import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/shadow.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/auth/presentation/register/register_controller.dart';
import 'package:vedx_frontend/features/auth/presentation/widgets/auth_widgets.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/date_picker.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/verify_otp.dart';

class UserRegistrationPage extends StatefulWidget {
  const UserRegistrationPage({super.key});

  @override
  State<UserRegistrationPage> createState() => _UserRegistrationPageState();
}

class _UserRegistrationPageState extends State<UserRegistrationPage> {
  final controller = Get.find<UserRegistrationController>();
  bool _isPrivacyPolicyAccepted = false;

  /// Tracks the previous step to determine AnimatedSwitcher slide direction.
  RegisterFormStep _previousStep = RegisterFormStep.personalInfo;

  // ---------------------------------------------------------------------------
  // STEP ORDERING (used only for slide direction)
  // ---------------------------------------------------------------------------
  static int _orderOf(RegisterFormStep step) {
    switch (step) {
      case RegisterFormStep.personalInfo:
        return 0;
      case RegisterFormStep.contactInfo:
        return 1;
      case RegisterFormStep.passwordSetup:
        return 2;
      case RegisterFormStep.success:
        return 3;
    }
  }

  // ---------------------------------------------------------------------------
  // BACK NAVIGATION
  // ---------------------------------------------------------------------------
  void _goBack() {
    if (controller.showOtpVerification.value) {
      controller.showOtpVerification.value = false;
      return;
    }

    final current = controller.step.value;
    switch (current) {
      case RegisterFormStep.passwordSetup:
        controller.step.value = RegisterFormStep.contactInfo;
      case RegisterFormStep.contactInfo:
        controller.step.value = RegisterFormStep.personalInfo;
      case RegisterFormStep.personalInfo:
      case RegisterFormStep.success:
        NavigationUtils.pop(context);
    }
  }

  // ---------------------------------------------------------------------------
  // PRIVACY POLICY SHEET
  // ---------------------------------------------------------------------------
  void _showPrivacyPolicy(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      title: "Privacy Policy & Terms",
      subtitle: "Your privacy matters. Review our policies before accepting.",
      showCloseButton: false,
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: AppSpacing.md,
                  bottom: AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.bodyMedium(
                      "Welcome to VEDX! We are dedicated to providing a secure "
                      "educational ecosystem. Under India's Digital Personal "
                      "Data Protection Act, 2023 (DPDP Act), we are committed "
                      "to safeguarding your personal information and ensuring "
                      "you have complete control over it.",
                      color: AppColors.onSurfaceVariant(context),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _policySection(
                      context,
                      "1. What Information We Collect",
                      "• Basic details: Your full name, date of birth, and gender.\n"
                          "• Identity verification: Your 12-digit Aadhaar number "
                          "to verify authenticity.\n"
                          "• Contact details: Your mobile number for secure "
                          "logins and updates.",
                    ),
                    _policySection(
                      context,
                      "2. Why We Collect It",
                      "• Authenticity: To ensure every account belongs to a "
                          "verified user.\n"
                          "• Security: To protect our digital classrooms and "
                          "services from fraud.\n"
                          "• Service Delivery: To personalize educational "
                          "content and send platform updates.",
                    ),
                    _policySection(
                      context,
                      "3. How We Use & Share Your Data",
                      "• Verification: Your Aadhaar details are verified using "
                          "secure government identity services. We do not store "
                          "raw Aadhaar credentials permanently on unencrypted "
                          "systems.\n"
                          "• No third-party sales: We do not sell your personal "
                          "data. It is only shared when legally requested by "
                          "regulatory authorities or trusted service providers "
                          "working directly on our behalf.",
                    ),
                    _policySection(
                      context,
                      "4. How We Protect Your Data",
                      "• Strong Encryption: All data transferred is encrypted "
                          "using industry-standard protocols.\n"
                          "• Restrictive Access: Only authorized VEDX staff "
                          "can access system records, subject to strict "
                          "confidentiality agreements.",
                    ),
                    _policySection(
                      context,
                      "5. How Long We Keep It",
                      "• We retain your information only as long as your "
                          "account is active or as necessary to fulfill "
                          "regulatory compliance under Indian laws. When no "
                          "longer needed, it is deleted securely.",
                    ),
                    _policySection(
                      context,
                      "6. Your Privacy Rights",
                      "You have full control over your information. You have "
                          "the right to:\n"
                          "• Access & Correct your details at any time through "
                          "Settings.\n"
                          "• Withdraw Consent for data processing. Note that "
                          "withdrawing verification consent may restrict access "
                          "to certified features.\n"
                          "• Request Deletion of your profile where applicable.",
                    ),
                    _policySection(
                      context,
                      "7. Queries & Grievances",
                      "If you have any questions, concerns, or requests "
                          "regarding your data, please contact our Grievance "
                          "Officer at:\n"
                          "📧 Email: grievances@vedx.org\n"
                          "📍 Address: VEDX Security Office, New Delhi, India.",
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Fixed bottom actions
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: "Cancel",
                    variant: AppButtonVariant.outlined,
                    onPressed: () => NavigationUtils.pop(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppButton(
                    label: "Accept",
                    onPressed: () {
                      setState(() => _isPrivacyPolicyAccepted = true);
                      NavigationUtils.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _policySection(BuildContext context, String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.titleMedium(title, fontWeight: FontWeight.bold),
        const SizedBox(height: AppSpacing.xs),
        AppText.bodyMedium(content, color: AppColors.onSurfaceVariant(context)),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BUILD
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return AuthLayout(onBack: _goBack, card: _buildCard(context));
  }

  // ---------------------------------------------------------------------------
  // CARD WRAPPER (with animated step transitions)
  // ---------------------------------------------------------------------------
  Widget _buildCard(BuildContext context) {
    return AppCard(
      shadows: AppShadows.xl,
      borderRadius: AppRadius.xl,
      color: AppColors.surface(context),
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: EdgeInsets.zero,
      child: Obx(() {
        final showOtp = controller.showOtpVerification.value;
        final currentStep = controller.step.value;
        final isForward = _orderOf(currentStep) >= _orderOf(_previousStep);

        if (currentStep != _previousStep) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _previousStep = currentStep;
          });
        }

        // OTP view takes over the card content entirely
        if (showOtp) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.0, 0.15),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Column(
              key: const ValueKey("verifyOtp"),
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AuthStepHeader(
                  title: "Enter Verification Code",
                  subtitle:
                      "We've sent an OTP to ${controller.maskedPhone.value}",
                  showBackButton: true,
                  onBackPressed: _goBack,
                ),
                SizedBox(height: AppSpacing.lg),

                Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: AppVerifyOtpWidget(
                    phoneNumber: controller.maskedPhone.value,
                    resendDurationSeconds:
                        controller.resendDurationSeconds.value,
                    onVerified: controller.verifyOtpAndRegister,
                    onResend: controller.resendRegistrationOTP,
                  ),
                ),
              ],
            ),
          );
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
      case RegisterFormStep.personalInfo:
        return _personalInfoStep(context);
      case RegisterFormStep.contactInfo:
        return _contactInfoStep(context);
      case RegisterFormStep.passwordSetup:
        return _passwordSetupStep(context);
      case RegisterFormStep.success:
        return _successStep(context);
    }
  }

  // ---------------------------------------------------------------------------
  // PERSONAL INFO STEP
  // ---------------------------------------------------------------------------
  Widget _personalInfoStep(BuildContext context) {
    return Column(
      key: const ValueKey(RegisterFormStep.personalInfo),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        const AuthStepHeader(
          title: "Register",
          subtitle: "Let's get started with your basic information.",
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppTextField(
                label: "Name",
                controller: controller.nameController,
                hintText: "Enter your full name",
                prefixIcon: const Icon(Icons.person_outline_rounded),
                maxLength: 100,
                inputFormatters: [AppMasks.personName()],
                isRequired: true,
              ),
              Obx(
                () => AppDatePicker(
                  label: "Date of birth",
                  value: controller.selectedDate.value,
                  onChanged: (date) => controller.selectedDate.value = date,
                  firstDate: DateTime(1900),
                  lastDate: DateTime.now(),
                  prefixIcon: const Icon(
                    Icons.calendar_today_outlined,
                    size: AppIconSize.sm,
                  ),
                  hintText: "Select DOB",
                  isRequired: true,
                ),
              ),
              Obx(
                () => AppDropdown<Gender>(
                  label: "Gender",
                  initialValue: controller.selectedGender.value,
                  items: Gender.values,
                  labelBuilder: (Gender p1) => p1.label,
                  leadingBuilder: (Gender p1) => p1.icon,
                  onChanged: (val) => controller.selectedGender.value = val,
                  hintText: "Select Gender",
                  isRequired: true,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: "Next  →",
                color: AppColors.primary(context),
                onPressed: () {
                  if (controller.validatePersonalInfo()) {
                    controller.step.value = RegisterFormStep.contactInfo;
                  }
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AuthPromptRow(
                promptText: "Already have a VEDX account? ",
                actionText: "Login",
                onTap: () => Get.toNamed(AppRoutes.auth.login),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // CONTACT INFO STEP
  // ---------------------------------------------------------------------------
  Widget _contactInfoStep(BuildContext context) {
    return Column(
      key: const ValueKey(RegisterFormStep.contactInfo),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthStepHeader(
          title: "Verify Identity",
          subtitle: "Provide Aadhaar and phone to verify.",
          showBackButton: true,
          onBackPressed: _goBack,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppTextField(
                label: "Aadhaar Number",
                controller: controller.aadhaarController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.badge_outlined),
                inputFormatters: [AppMasks.aadhaar()],
                suffixIcon: _AadhaarMatchIcon(
                  controller1: controller.aadhaarController,
                  controller2: controller.reAadhaarController,
                ),
                hintText: "12-digit Aadhaar number",
                isRequired: true,
              ),
              AppTextField(
                label: "Re-enter Aadhaar",
                controller: controller.reAadhaarController,
                keyboardType: TextInputType.number,
                prefixIcon: const Icon(Icons.badge_outlined),
                inputFormatters: [AppMasks.aadhaar()],
                suffixIcon: _AadhaarMatchIcon(
                  controller1: controller.aadhaarController,
                  controller2: controller.reAadhaarController,
                ),
                hintText: "Confirm Aadhaar number",
                isRequired: true,
              ),
              AppTextField(
                label: "Phone Number",
                controller: controller.phoneController,
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_android_outlined),
                inputFormatters: [AppMasks.phone()],
                hintText: "10-digit mobile number",
                isRequired: true,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: "Next  →",
                color: AppColors.primary(context),
                onPressed: () {
                  if (controller.validateContactInfo()) {
                    controller.step.value = RegisterFormStep.passwordSetup;
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PASSWORD SETUP STEP
  // ---------------------------------------------------------------------------
  Widget _passwordSetupStep(BuildContext context) {
    return Column(
      key: const ValueKey(RegisterFormStep.passwordSetup),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AuthStepHeader(
          title: "Set Password",
          subtitle: "Create a strong password.",
          showBackButton: true,
          onBackPressed: _goBack,
        ),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              Obx(
                () => AppTextField(
                  label: "Password",
                  controller: controller.passwordController,
                  obscureText: controller.isPasswordHidden.value,
                  keyboardType: TextInputType.visiblePassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: Icon(
                    controller.isPasswordHidden.value
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                  ),
                  onSuffixIconPressed: () =>
                      controller.isPasswordHidden.toggle(),
                  hintText: "Choose a strong password",
                  isRequired: true,
                  hasBottomMargin: false,
                ),
              ),

              const SizedBox(height: AppSpacing.xs),

              Obx(
                () => _PasswordStrengthIndicator(
                  password: controller.passwordController.text,
                  strength: controller.passwordStrength.value,
                  label: controller.passwordStrengthLabel.value,
                  color: controller.passwordStrengthColor.value,
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              Obx(
                () => AppTextField(
                  label: "Confirm Password",
                  controller: controller.confirmPasswordController,
                  obscureText: controller.isConfirmPasswordHidden.value,
                  keyboardType: TextInputType.visiblePassword,
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: _PasswordConfirmSuffixIcon(
                    controller1: controller.passwordController,
                    controller2: controller.confirmPasswordController,
                    isHidden: controller.isConfirmPasswordHidden.value,
                    onToggleVisibility: () =>
                        controller.isConfirmPasswordHidden.toggle(),
                  ),
                  hintText: "Re-enter your password",
                  isRequired: true,
                ),
              ),

              // Privacy Policy Consent
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 24,
                    width: 24,
                    child: Checkbox(
                      value: _isPrivacyPolicyAccepted,
                      activeColor: AppColors.primary(context),
                      onChanged: (val) {
                        if (val == true) {
                          _showPrivacyPolicy(context);
                        } else {
                          setState(() => _isPrivacyPolicyAccepted = false);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _showPrivacyPolicy(context),
                      child: RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.onSurface(context),
                          ),
                          children: [
                            const TextSpan(text: "I agree to the "),
                            TextSpan(
                              text: "Privacy Policy",
                              style: TextStyle(
                                color: AppColors.primary(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: " and "),
                            TextSpan(
                              text: "Terms",
                              style: TextStyle(
                                color: AppColors.primary(context),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(text: "."),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: "Register",
                shape: AppButtonShape.capsule,
                color: AppColors.primary(context),
                isLoading: controller.isLoading.value,
                onPressed: _isPrivacyPolicyAccepted
                    ? controller.initiateRegistration
                    : () {
                        AppSnackBar.showError(
                          "Please agree to the Privacy Policy and Terms of Service to proceed.",
                        );
                      },
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SUCCESS STEP
  // ---------------------------------------------------------------------------
  Widget _successStep(BuildContext context) {
    return Column(
      key: const ValueKey(RegisterFormStep.success),
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_outline_rounded,
                  size: 80,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppText.headlineSmall(
                "Registration Successful!",
                fontWeight: FontWeight.bold,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              AppText.bodyMedium(
                "Your VEDX account has been created successfully. You can now login to access the platform.",
                color: AppColors.onSurfaceVariant(context),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(
                label: "Back to Login  →",
                shape: AppButtonShape.capsule,
                color: AppColors.primary(context),
                onPressed: () => Get.toNamed(AppRoutes.auth.login),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// AADHAAR MATCH ICON
// -----------------------------------------------------------------------------
class _AadhaarMatchIcon extends StatelessWidget {
  final TextEditingController controller1;
  final TextEditingController controller2;

  const _AadhaarMatchIcon({
    required this.controller1,
    required this.controller2,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller1, controller2]),
      builder: (context, _) {
        final c1 = controller1.text.replaceAll(' ', '');
        final c2 = controller2.text.replaceAll(' ', '');
        final matched = c1.length == 12 && c2.length == 12 && c1 == c2;
        if (!matched) return const SizedBox.shrink();
        return const Icon(Icons.check_circle_rounded, color: Colors.green);
      },
    );
  }
}

// -----------------------------------------------------------------------------
// PASSWORD CONFIRM SUFFIX ICON
// -----------------------------------------------------------------------------
class _PasswordConfirmSuffixIcon extends StatelessWidget {
  final TextEditingController controller1;
  final TextEditingController controller2;
  final bool isHidden;
  final VoidCallback onToggleVisibility;

  const _PasswordConfirmSuffixIcon({
    required this.controller1,
    required this.controller2,
    required this.isHidden,
    required this.onToggleVisibility,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller1, controller2]),
      builder: (context, _) {
        final p1 = controller1.text;
        final p2 = controller2.text;
        final matched = p1.isNotEmpty && p2.isNotEmpty && p1 == p2;

        if (matched) {
          return const Icon(Icons.check_circle_rounded, color: Colors.green);
        }

        return IconButton(
          icon: Icon(
            isHidden
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          onPressed: onToggleVisibility,
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// PASSWORD STRENGTH INDICATOR (Minimalist 4-segment design)
// -----------------------------------------------------------------------------
class _PasswordStrengthIndicator extends StatelessWidget {
  final String password;
  final double strength;
  final String label;
  final Color color;

  const _PasswordStrengthIndicator({
    required this.password,
    required this.strength,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final displayLabel = password.isEmpty ? "Password strength" : label;
    final displayColor = password.isEmpty
        ? AppColors.onSurfaceVariant(context).withValues(alpha: 0.5)
        : color;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: List.generate(4, (index) {
              final segmentThreshold = (index + 1) * 0.25;
              final isActive =
                  password.isNotEmpty && strength >= (segmentThreshold - 0.05);

              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 4,
                  margin: EdgeInsets.only(right: index < 3 ? AppSpacing.xs : 0),
                  decoration: BoxDecoration(
                    color: isActive
                        ? displayColor
                        : AppColors.outline(context).withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.bodySmall(
                "Password strength",
                fontSize: 12,
                fontWeight: FontWeight.normal,
              ),
              if (password.isNotEmpty)
                AppChip(label: displayLabel, color: displayColor),
            ],
          ),
        ],
      ),
    );
  }
}
