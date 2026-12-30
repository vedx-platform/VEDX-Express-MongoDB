import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/presentation/settings/settings_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/toggle.dart';

class ChangePrivacyPage extends StatefulWidget {
  const ChangePrivacyPage({super.key});

  @override
  State<ChangePrivacyPage> createState() => _ChangePrivacyPageState();
}

class _ChangePrivacyPageState extends State<ChangePrivacyPage> {
  final SettingsController controller = Get.find<SettingsController>();
  bool? _isPrivate;

  @override
  void initState() {
    super.initState();
    if (controller.user.value == null) {
      controller.loadUser().then((_) {
        if (mounted) {
          setState(() {
            _isPrivate = controller.user.value?.isPrivate ?? false;
          });
        }
      });
    } else {
      _isPrivate = controller.user.value?.isPrivate ?? false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Privacy Settings'),
      body: Obx(() {
        if (controller.loadingUser.value && _isPrivate == null) {
          return const Center(child: CircularProgressIndicator());
        }

        if (_isPrivate == null) {
          return const Center(
            child: AppText.bodyMedium('Failed to load user details'),
          );
        }

        return Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              AppToggle(
                label: 'Private Account',
                helperText:
                    'When your account is private, only users you approve can see your profile and details.',

                value: _isPrivate!,
                onChanged: (val) {
                  setState(() {
                    _isPrivate = val;
                  });
                },
              ),
              const Spacer(),
              AppButton(
                label: 'Save Changes',
                onPressed: () async {
                  final success = await controller.updatePrivacy({
                    'isPrivate': _isPrivate!,
                  });
                  if (success) Get.back();
                },
                isLoading: controller.updating.value,
              ),
              SizedBox(height: AppSpacing.lg),
            ],
          ),
        );
      }),
    );
  }
}
