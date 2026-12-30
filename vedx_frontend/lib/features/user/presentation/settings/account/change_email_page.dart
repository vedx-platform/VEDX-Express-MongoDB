import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/presentation/settings/settings_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/widgets/verify_otp.dart';

class ChangeEmailPage extends StatefulWidget {
  const ChangeEmailPage({super.key});

  @override
  State<ChangeEmailPage> createState() => _ChangeEmailPageState();
}

class _ChangeEmailPageState extends State<ChangeEmailPage> {
  final SettingsController controller = Get.find<SettingsController>();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _loaded = false;

  bool _showOtp = false;

  @override
  void initState() {
    super.initState();
    if (controller.user.value == null) {
      controller.loadUser().then((_) {
        if (mounted) {
          setState(() {
            _emailController.text = controller.user.value?.email ?? '';
            _loaded = true;
          });
        }
      });
    } else {
      _emailController.text = controller.user.value?.email ?? '';
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Change Email'),
      body: Obx(() {
        if (controller.loadingUser.value && !_loaded) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_showOtp) {
          return AppVerifyOtpWidget(
            phoneNumber: controller.maskedPhone.value.isNotEmpty
                ? controller.maskedPhone.value
                : (controller.user.value?.phone ?? ''),
            resendDurationSeconds: controller.resendDurationSeconds.value,
            onVerified: (otp) async {
              final success = await controller.verifyChangeEmail(
                _emailController.text.trim(),
                otp,
              );
              if (success) {
                Get.back(); // Pop ChangeEmailPage
              }
            },
            onResend: () =>
                controller.requestChangeEmail(_emailController.text),
          );
        }

        return Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.bodyMedium(
                  'To update your email address, please enter the new email below. An OTP will be sent to your registered phone number to verify this change.',
                  color: AppColors.onSurfaceVariant(context),
                ),
                SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _emailController,
                  label: 'New Email Address',
                  hintText: 'e.g. john.doe@example.com',
                  prefixIcon: const Icon(Icons.email_outlined),
                  keyboardType: TextInputType.emailAddress,
                  isRequired: true,
                  maxLength: 100,
                  validator: FormBuilderValidators.email(
                    errorText: 'Please enter a valid email address',
                    checkNullOrEmpty: false,
                  ),
                ),
                const Spacer(),
                AppButton(
                  label: 'Send Verification OTP',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final success = await controller.requestChangeEmail(
                        _emailController.text,
                      );
                      if (success) {
                        setState(() => _showOtp = true);
                      }
                    }
                  },
                  isLoading: controller.updating.value,
                ),
                SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        );
      }),
    );
  }
}
