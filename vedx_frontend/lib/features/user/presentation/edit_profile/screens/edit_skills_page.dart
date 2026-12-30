import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

class EditSkillsPage extends StatefulWidget {
  const EditSkillsPage({super.key});

  @override
  State<EditSkillsPage> createState() => _EditSkillsPageState();
}

class _EditSkillsPageState extends State<EditSkillsPage> {
  late final TextEditingController _skillController;
  final RxList<String> _skills = <String>[].obs;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _skillController = TextEditingController();
  }

  @override
  void dispose() {
    _skillController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<EditProfileController>();

    return AppScaffold(
      appBar: const AppAppBar(title: "Edit Skills & Expertise"),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!_initialized) {
          final initial = controller.user.value?.skills ?? [];
          _skills.assignAll(initial);
          _initialized = true;
        }

        return Padding(
          padding: EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AppText.titleMedium("Add Skills"),
              SizedBox(height: AppSpacing.xs),
              AppText.bodySmall(
                "Type a skill name and tap Add or press Enter to add it to your profile.",
                color: AppColors.onSurfaceVariant(context),
              ),
              SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: AppTextField(
                      controller: _skillController,
                      hintText: "e.g. Mathematics, Pedagogy, Problem Solving",
                      prefixIcon: const Icon(Icons.psychology_outlined),
                      onSubmitted: (value) {
                        if (value.trim().isNotEmpty) {
                          if (!_skills.contains(value.trim())) {
                            _skills.add(value.trim());
                          }
                          _skillController.clear();
                        }
                      },
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: AppButton(
                      label: "Add",
                      onPressed: () {
                        final val = _skillController.text.trim();
                        if (val.isNotEmpty) {
                          if (!_skills.contains(val)) {
                            _skills.add(val);
                          }
                          _skillController.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppSpacing.lg),
              const AppText.titleMedium("Your Skills"),
              SizedBox(height: AppSpacing.sm),
              Expanded(
                child: Obx(() {
                  if (_skills.isEmpty) {
                    return const AppStateView(
                      type: AppStateViewType.noData,
                      title: "No skills added yet",
                      subtitle:
                          "Search and add your skills to populate your profile.",
                    );
                  }

                  return SingleChildScrollView(
                    child: Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: _skills
                          .map(
                            (skill) => AppChip(
                              label: skill,
                              showClose: true,
                              onClose: () => _skills.remove(skill),
                              size: AppChipSize.large,
                            ),
                          )
                          .toList(),
                    ),
                  );
                }),
              ),
              SizedBox(height: AppSpacing.md),
              AppButton(
                label: "Save Skills",
                isLoading: controller.isSubmitting.value,
                onPressed: () async {
                  final res = await controller.submitSection({
                    'skills': _skills.toList(),
                  });
                  if (res.success) {
                    Get.back();
                  }
                },
              ),
            ],
          ),
        );
      }),
    );
  }
}
