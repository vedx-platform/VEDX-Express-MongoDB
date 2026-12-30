import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/presentation/settings/settings_controller.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/widgets/verify_otp.dart';

class ChangePhonePage extends StatefulWidget {
  const ChangePhonePage({super.key});

  @override
  State<ChangePhonePage> createState() => _ChangePhonePageState();
}

enum ChangePhoneStep {
  requestCurrent,
  verifyCurrentAndInputNew,
  verifyNewPhone,
}

class _ChangePhonePageState extends State<ChangePhonePage> {
  final SettingsController controller = Get.find<SettingsController>();
  final _formKey = GlobalKey<FormState>();
  final _currentOtpController = TextEditingController();
  final _newPhoneController = TextEditingController();

  ChangePhoneStep _currentStep = ChangePhoneStep.requestCurrent;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (controller.user.value == null) {
      controller.loadUser().then((_) {
        if (mounted) {
          setState(() {
            _loaded = true;
          });
        }
      });
    } else {
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _currentOtpController.dispose();
    _newPhoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Change Phone'),
      body: Obx(() {
        if (controller.loadingUser.value && !_loaded) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_currentStep == ChangePhoneStep.requestCurrent) ...[
                  AppText.bodyMedium(
                    'To change your registered phone number, we must first verify your identity. We will send an OTP to your current registered number: ${controller.user.value?.phone ?? ''}',
                    color: AppColors.onSurfaceVariant(context),
                  ),
                  const Spacer(),
                  AppButton(
                    label: 'Send OTP to Current Number',
                    onPressed: () async {
                      final success = await controller
                          .requestChangePhoneCurrent();
                      if (success) {
                        setState(() {
                          _currentStep =
                              ChangePhoneStep.verifyCurrentAndInputNew;
                        });
                      }
                    },
                    isLoading: controller.updating.value,
                  ),
                ] else if (_currentStep ==
                    ChangePhoneStep.verifyCurrentAndInputNew) ...[
                  AppText.bodyMedium(
                    'Please enter the OTP sent to your current number, and provide your new 10-digit Indian phone number.',
                    color: AppColors.onSurfaceVariant(context),
                  ),
                  SizedBox(height: AppSpacing.xl),
                  AppTextField(
                    controller: _currentOtpController,
                    label: 'Current Phone OTP',
                    hintText: 'e.g. 123456',
                    prefixIcon: const Icon(Icons.lock_outline),
                    keyboardType: TextInputType.number,
                    isRequired: true,
                    inputFormatters: [AppMasks.otp()],
                    validator: FormBuilderValidators.numeric(
                      errorText: 'OTP must be a 6-digit number',
                      checkNullOrEmpty: false,
                    ),
                  ),
                  SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: _newPhoneController,
                    label: 'New Phone Number',
                    hintText: 'e.g. 98765 43210',
                    prefixIcon: const Icon(Icons.phone_android_outlined),
                    keyboardType: TextInputType.phone,
                    isRequired: true,
                    inputFormatters: [AppMasks.phone()],
                    validator: (val) {
                      final digits = (val ?? '').replaceAll(' ', '');
                      if (digits.isNotEmpty && digits.length != 10) {
                        return 'Please enter a valid 10-digit number';
                      }
                      return null;
                    },
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: 'Cancel',
                          variant: AppButtonVariant.outlined,
                          onPressed: () {
                            setState(() {
                              _currentStep = ChangePhoneStep.requestCurrent;
                              _currentOtpController.clear();
                              _newPhoneController.clear();
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppButton(
                          label: 'Verify & Send OTP',
                          onPressed: () async {
                            if (_formKey.currentState!.validate()) {
                              final rawPhone = _newPhoneController.text
                                  .replaceAll(' ', '');
                              final success = await controller
                                  .verifyChangePhoneCurrent(
                                    _currentOtpController.text,
                                    rawPhone,
                                  );
                              if (success) {
                                setState(() {
                                  _currentStep = ChangePhoneStep.verifyNewPhone;
                                });
                              }
                            }
                          },
                          isLoading: controller.updating.value,
                        ),
                      ),
                    ],
                  ),
                ] else if (_currentStep == ChangePhoneStep.verifyNewPhone) ...[
                  AppVerifyOtpWidget(
                    phoneNumber: controller.maskedPhone.value.isNotEmpty
                        ? controller.maskedPhone.value
                        : _newPhoneController.text,
                    resendDurationSeconds:
                        controller.resendDurationSeconds.value,
                    onVerified: (otp) async {
                      final rawPhone = _newPhoneController.text.replaceAll(' ', '');
                      final success = await controller.verifyChangePhoneNew(
                        rawPhone,
                        otp,
                      );
                      if (success) {
                        Get.back(); // Pop ChangePhonePage
                      }
                    },
                    onResend: () => controller.verifyChangePhoneCurrent(
                      _currentOtpController.text,
                      _newPhoneController.text,
                    ),
                  ),
                ],
                SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        );
      }),
    );
  }
}
