import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/features/auth/presentation/forgot_password/forgot_password_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/verify_otp.dart';

class ForgotPasswordPage extends GetView<ForgotPasswordController> {
  ForgotPasswordPage({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentStep = controller.step.value;

      return AppScaffold(
        appBar: AppAppBar(
          title: _getTitle(currentStep),
          onLeadingIconPressed: () {
            if (currentStep == ForgotStep.reset) {
              controller.step.value = ForgotStep.verifyOtp;
            } else if (currentStep == ForgotStep.verifyOtp) {
              controller.step.value = ForgotStep.phone;
            } else {
              NavigationUtils.pop(context);
            }
          },
        ),
        body: currentStep == ForgotStep.verifyOtp
            ? AppVerifyOtpWidget(
                phoneNumber: controller.phone ?? '',
                resendDurationSeconds: controller.resendDurationSeconds.value,
                onVerified: (otp) async {
                  await controller.verifyOtp(otp);
                },
                onResend: () => controller.sendOtp(),
              )
            : Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (currentStep == ForgotStep.phone) ...[
                        AppText.bodyMedium(
                          'To reset your password, please enter your registered 10-digit phone number below. An OTP will be sent to verify your identity.',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                        SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          controller: controller.phoneController,
                          label: 'Phone Number',
                          hintText: 'e.g. 9876543210',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          keyboardType: TextInputType.phone,
                          isRequired: true,
                          inputFormatters: [AppMasks.phone()],
                          validator: (val) {
                            final digits = (val ?? '').replaceAll(' ', '');
                            if (digits.isEmpty || digits.length != 10) {
                              return 'Please enter a valid 10-digit phone number';
                            }
                            return null;
                          },
                        ),
                        const Spacer(),
                        AppButton(
                          label: 'Send Verification OTP',
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              await controller.sendOtp();
                            }
                          },
                          isLoading: controller.isLoading.value,
                        ),
                      ] else if (currentStep == ForgotStep.reset) ...[
                        AppText.bodyMedium(
                          'Please enter and confirm your new password below. Make sure it is at least 8 characters long.',
                          color: AppColors.onSurfaceVariant(context),
                        ),
                        SizedBox(height: AppSpacing.xl),
                        AppTextField(
                          controller: controller.newPasswordController,
                          label: 'New Password',
                          hintText: 'Enter at least 8 characters',
                          prefixIcon: const Icon(Icons.lock_outline),
                          obscureText: true,
                          isRequired: true,
                          validator: FormBuilderValidators.minLength(
                            8,
                            errorText: 'Password must be at least 8 characters',
                            checkNullOrEmpty: false,
                          ),
                        ),
                        SizedBox(height: AppSpacing.md),
                        AppTextField(
                          controller: controller.confirmPasswordController,
                          label: 'Confirm Password',
                          hintText: 'Confirm your new password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          obscureText: true,
                          isRequired: true,
                          validator: FormBuilderValidators.equal(
                            controller.newPasswordController.text,
                            errorText: 'Passwords do not match',
                            checkNullOrEmpty: false,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: AppButton(
                                label: 'Back',
                                variant: AppButtonVariant.outlined,
                                onPressed: () {
                                  controller.step.value = ForgotStep.phone;
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppButton(
                                label: 'Reset Password',
                                onPressed: () async {
                                  if (_formKey.currentState!.validate()) {
                                    await controller.resetPassword();
                                  }
                                },
                                isLoading: controller.isLoading.value,
                              ),
                            ),
                          ],
                        ),
                      ],
                      SizedBox(height: AppSpacing.lg),
                    ],
                  ),
                ),
              ),
      );
    });
  }

  String _getTitle(ForgotStep step) {
    switch (step) {
      case ForgotStep.phone:
        return 'Forgot Password';
      case ForgotStep.verifyOtp:
        return 'Verify OTP';
      case ForgotStep.reset:
        return 'Reset Password';
    }
  }
}
