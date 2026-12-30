import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/data/enums/education_level_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/score_type_enum.dart';
import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditEducationPage extends GetView<EditProfileController> {
  const EditEducationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(
        title: "Education Qualifications",
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            tooltip: "Add Education",
            onPressed: () => _openEducationForm(context),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final u = controller.user.value;
        if (u == null) {
          return const AppStateView(
            type: AppStateViewType.noData,
            title: "User profile not found",
            subtitle: "The requested user profile details could not be found.",
          );
        }

        final eduList = u.education ?? <UserEducationModel>[];

        if (eduList.isEmpty) {
          return AppStateView(
            type: AppStateViewType.noData,
            title: "No education entries added yet",
            subtitle: "Click below to add your academic qualifications.",
            action: AppButton(
              label: "Add Qualification",
              leading: Icons.add_rounded,
              onPressed: () => _openEducationForm(context),
            ),
          );
        }

        return ListView.separated(
          padding: EdgeInsets.all(AppSpacing.md),
          itemCount: eduList.length,
          separatorBuilder: (ctx, i) => SizedBox(height: AppSpacing.md),
          itemBuilder: (context, index) {
            final e = eduList[index];
            return AppCard(
              padding: EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(AppSpacing.xs),
                        decoration: BoxDecoration(
                          color: AppColors.primaryContainer(context),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.school,
                          color: AppColors.primary(context),
                          size: 20,
                        ),
                      ),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText.titleMedium(e.level.label),
                            if (e.course != null && e.course!.isNotEmpty)
                              AppText.bodySmall(
                                e.course!,
                                color: AppColors.onSurfaceVariant(context),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 20),
                        onPressed: () => _openEducationForm(
                          context,
                          existing: e,
                          index: index,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 20,
                        ),
                        onPressed: () => _confirmDelete(context, index),
                      ),
                    ],
                  ),
                  const Divider(height: 20),
                  _buildRow("Institution", e.institutionName),
                  if (e.boardOrUniversity != null)
                    _buildRow("Board/University", e.boardOrUniversity!),
                  if (e.specialization != null)
                    _buildRow("Specialization", e.specialization!),
                  _buildRow(
                    "Duration",
                    "${DateFormat.yMMM().format(e.startDate)} - ${e.isCurrent ? 'Present' : (e.endDate != null ? DateFormat.yMMM().format(e.endDate!) : 'N/A')}",
                  ),
                  if (e.scoreType != ScoreType.none && e.score != null)
                    _buildRow("Score", "${e.scoreType.label}: ${e.score}"),
                ],
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: AppText.bodySmall(label, color: Colors.grey.shade600),
          ),
          Expanded(
            child: AppText.bodyMedium(value, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, int index) async {
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: "Delete Qualification",
      content: "Are you sure you want to remove this education entry?",
    );

    if (confirmed == true) {
      final currentList = List<UserEducationModel>.from(
        controller.user.value?.education ?? [],
      );
      currentList.removeAt(index);
      await _saveEducationList(currentList);
    }
  }

  Future<void> _saveEducationList(List<UserEducationModel> list) async {
    final payloadList = list.map((e) => e.toJson()).toList();
    await controller.submitSection({'education': payloadList});
  }

  void _openEducationForm(
    BuildContext context, {
    UserEducationModel? existing,
    int? index,
  }) {
    final initialValues = {
      'level': existing?.level ?? EducationLevel.undergraduate,
      'institutionName': existing?.institutionName ?? '',
      'boardOrUniversity': existing?.boardOrUniversity ?? '',
      'course': existing?.course ?? '',
      'specialization': existing?.specialization ?? '',
      'scoreType': existing?.scoreType ?? ScoreType.none,
      'score': existing?.score ?? '',
      'startDate': existing?.startDate ?? DateTime.now(),
      'endDate': existing?.endDate,
      'isCurrent': existing?.isCurrent ?? false,
    };

    Get.to(
      () => AppGenericFormPage(
        title: existing == null ? "Add Qualification" : "Edit Qualification",
        initialValues: initialValues,
        onValuesChanged: (values, setValue) {
          if (values['isCurrent'] == true) {
            setValue('endDate', null);
          }
          if (values['scoreType'] == ScoreType.none) {
            setValue('score', '');
          }
        },
        onSubmit: (formValues) async {
          final levelVal =
              formValues['level'] as EducationLevel? ??
              EducationLevel.undergraduate;
          final instVal =
              formValues['institutionName']?.toString().trim() ?? '';
          final boardVal = formValues['boardOrUniversity']?.toString().trim();
          final courseVal = formValues['course']?.toString().trim();
          final specVal = formValues['specialization']?.toString().trim();
          final scoreTypeVal =
              formValues['scoreType'] as ScoreType? ?? ScoreType.none;
          final scoreVal = formValues['score']?.toString().trim();
          final startDateVal =
              formValues['startDate'] as DateTime? ?? DateTime.now();
          final isCurrentVal = formValues['isCurrent'] == true;
          final endDateVal = isCurrentVal
              ? null
              : formValues['endDate'] as DateTime?;

          final newModel = UserEducationModel(
            id: existing?.id ?? '',
            level: levelVal,
            institutionName: instVal,
            boardOrUniversity: boardVal != null && boardVal.isNotEmpty
                ? boardVal
                : null,
            course: courseVal != null && courseVal.isNotEmpty
                ? courseVal
                : null,
            specialization: specVal != null && specVal.isNotEmpty
                ? specVal
                : null,
            startDate: startDateVal,
            endDate: endDateVal,
            isCurrent: isCurrentVal,
            scoreType: scoreTypeVal,
            score: scoreVal != null && scoreVal.isNotEmpty ? scoreVal : null,
          );

          final currentList = List<UserEducationModel>.from(
            controller.user.value?.education ?? [],
          );
          if (existing != null && index != null) {
            currentList[index] = newModel;
          } else {
            currentList.add(newModel);
          }

          final payloadList = currentList.map((e) => e.toJson()).toList();
          final response = await controller.submitSection({
            'education': payloadList,
          });
          return response;
        },
        sections: [
          FormSection(
            title: existing == null
                ? "New Qualification"
                : "Edit Qualification",
            description:
                "Provide institution details, course, duration, and score.",
            fields: [
              AppDropdownFieldConfig<EducationLevel>(
                name: 'level',
                label: 'Education Level',
                isRequired: true,
                items: EducationLevel.values,
                labelBuilder: (l) => l.label,
                descriptionBuilder: (l) => l.description,
                leadingBuilder: (l) => l.icon,
              ),
              AppTextFieldConfig(
                name: 'institutionName',
                label: 'Institution Name',
                hintText: 'e.g. Stanford University',
                isRequired: true,
                maxLength: 150,
                validator: FormBuilderValidators.minLength(
                  2,
                  errorText: "Institution name must be at least 2 characters",
                  checkNullOrEmpty: false,
                ),
              ),
              AppTextFieldConfig(
                name: 'boardOrUniversity',
                label: 'Board / University',
                hintText: 'e.g. CBSE / State Board / Central University',
                maxLength: 100,
              ),
              AppTextFieldConfig(
                name: 'course',
                label: 'Course / Degree',
                hintText: 'e.g. Bachelor of Technology',
                maxLength: 100,
              ),
              AppTextFieldConfig(
                name: 'specialization',
                label: 'Specialization',
                hintText: 'e.g. Computer Science & Engineering',
                maxLength: 100,
              ),
              AppDropdownFieldConfig<ScoreType>(
                name: 'scoreType',
                label: 'Score Type',
                items: ScoreType.values,
                labelBuilder: (s) => s.label,
                leadingBuilder: (s) => s.icon,
              ),
              AppTextFieldConfig(
                name: 'score',
                label: 'Score / Grade',
                hintText: 'e.g. 8.5 or 85%',
                maxLength: 20,
              ),
              AppDateFieldConfig(
                name: 'startDate',
                label: 'Start Date',
                isRequired: true,
                firstDate: DateTime(1960),
                lastDate: DateTime.now(),
              ),
              const AppSwitchFieldConfig(
                name: 'isCurrent',
                label: 'Currently pursuing this qualification',
              ),
              AppDateFieldConfig(
                name: 'endDate',
                label: 'End Date',
                firstDate: DateTime(1960),
                lastDate: DateTime(2040),
                validator: (value) {
                  return null;
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
