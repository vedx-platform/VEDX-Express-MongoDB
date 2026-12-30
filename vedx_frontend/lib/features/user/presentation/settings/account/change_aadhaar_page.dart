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

class ChangeAadhaarPage extends StatefulWidget {
  const ChangeAadhaarPage({super.key});

  @override
  State<ChangeAadhaarPage> createState() => _ChangeAadhaarPageState();
}

class _ChangeAadhaarPageState extends State<ChangeAadhaarPage> {
  final SettingsController controller = Get.find<SettingsController>();
  final _formKey = GlobalKey<FormState>();
  final _aadhaarController = TextEditingController();
  bool _loaded = false;

  bool _showOtp = false;

  @override
  void initState() {
    super.initState();
    // Aadhaar is sensitive and hashed on database (select: false).
    // We do not pre-populate it on load for security.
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
    _aadhaarController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Change Aadhaar'),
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
              final rawDigits = _aadhaarController.text.replaceAll(' ', '');
              final success = await controller.verifyChangeAadhaar(
                rawDigits,
                otp,
              );
              if (success) {
                Get.back(); // Pop ChangeAadhaarPage
              }
            },
            onResend: () =>
                controller.requestChangeAadhaar(_aadhaarController.text),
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
                  'To update your Aadhaar number, please enter the new Aadhaar below. An OTP will be sent to your registered phone number to verify this change.',
                  color: AppColors.onSurfaceVariant(context),
                ),
                SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _aadhaarController,
                  label: 'Aadhaar Number',
                  hintText: 'e.g. 1234 5678 9012',
                  prefixIcon: const Icon(Icons.badge_outlined),
                  keyboardType: TextInputType.number,
                  isRequired: true,
                  inputFormatters: [AppMasks.aadhaar()],
                  validator: FormBuilderValidators.compose([
                    (val) {
                      final digits = (val ?? '').replaceAll(' ', '');
                      if (digits.isNotEmpty && digits.length != 12) {
                        return 'Aadhaar must be a 12-digit number';
                      }
                      return null;
                    },
                  ]),
                ),
                const Spacer(),
                AppButton(
                  label: 'Send Verification OTP',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final rawDigits = _aadhaarController.text.replaceAll(
                        ' ',
                        '',
                      );
                      final success = await controller.requestChangeAadhaar(
                        rawDigits,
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
