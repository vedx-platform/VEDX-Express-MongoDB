import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/auth/presentation/change_password/change_password_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';

class ChangePasswordPage extends GetView<ChangePasswordController> {
  const ChangePasswordPage({super.key});

  static final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(
        title: 'Change Password',
        subtitle:
            'To change your password, please enter your current password followed by your new password below.',
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Obx(() {
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    controller: controller.oldPassword,
                    label: 'Current Password',
                    hintText: 'Enter current password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    isRequired: true,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: controller.newPassword,
                    label: 'New Password',
                    hintText: 'Enter new password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    isRequired: true,
                    validator: FormBuilderValidators.minLength(
                      8,
                      errorText: 'Password must be at least 8 characters',
                      checkNullOrEmpty: false,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    controller: controller.reEnterPassword,
                    label: 'Re-enter Password',
                    hintText: 'Confirm new password',
                    prefixIcon: const Icon(Icons.lock_outline),
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    isRequired: true,
                    validator: FormBuilderValidators.equal(
                      controller.newPassword.text,
                      errorText: 'Passwords do not match',
                      checkNullOrEmpty: false,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: 'Update Password',
                    onPressed: controller.isLoading.value
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              controller.changePassword();
                            }
                          },
                    isLoading: controller.isLoading.value,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
