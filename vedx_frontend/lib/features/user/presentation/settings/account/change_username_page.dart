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

class ChangeUsernamePage extends StatefulWidget {
  const ChangeUsernamePage({super.key});

  @override
  State<ChangeUsernamePage> createState() => _ChangeUsernamePageState();
}

class _ChangeUsernamePageState extends State<ChangeUsernamePage> {
  final SettingsController controller = Get.find<SettingsController>();
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (controller.user.value == null) {
      controller.loadUser().then((_) {
        if (mounted) {
          setState(() {
            _usernameController.text = controller.user.value?.username ?? '';
            _loaded = true;
          });
        }
      });
    } else {
      _usernameController.text = controller.user.value?.username ?? '';
      _loaded = true;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Change Username'),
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
                AppText.bodyMedium(
                  'Your username is used to identify you on the platform. It must be unique.',
                  color: AppColors.onSurfaceVariant(context),
                ),
                SizedBox(height: AppSpacing.xl),
                AppTextField(
                  controller: _usernameController,
                  label: 'New Username',
                  hintText: 'e.g. john_doe',
                  prefixIcon: const Icon(Icons.alternate_email),
                  isRequired: true,
                  maxLength: 30,
                  validator: FormBuilderValidators.minLength(
                    3,
                    errorText: 'Username must be at least 3 characters',
                    checkNullOrEmpty: false,
                  ),
                ),
                const Spacer(),
                AppButton(
                  label: 'Update Username',
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      final success = await controller.changeUsername(
                        _usernameController.text,
                      );
                      if (success) Get.back();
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
