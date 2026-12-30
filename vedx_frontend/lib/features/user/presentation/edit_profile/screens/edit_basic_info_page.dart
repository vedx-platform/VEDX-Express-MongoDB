import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditBasicInfoPage extends GetView<EditProfileController> {
  const EditBasicInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const AppScaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      final u = controller.user.value;
      if (u == null) {
        return const AppScaffold(
          body: AppStateView(
            type: AppStateViewType.noData,
            title: 'Profile not found',
            subtitle: 'The requested user profile details could not be found.',
          ),
        );
      }

      final initialValues = {
        'name': u.name,
        'gender': u.gender,
        'dob': u.dob,
        'bio': u.bio,
      };

      return AppGenericFormPage(
        title: 'Edit Basic Information',
        initialValues: initialValues,
        onSubmit: (formValues) async {
          final genderVal = formValues['gender'];
          final payload = {
            if (formValues['name'] != null) 'name': formValues['name'],
            if (genderVal != null)
              'gender': genderVal is Gender ? genderVal.value : genderVal,
            if (formValues['dob'] != null)
              'dob': formValues['dob'] is DateTime
                  ? DateFormat(
                      'yyyy-MM-dd',
                    ).format(formValues['dob'] as DateTime)
                  : formValues['dob'],
            if (formValues['bio'] != null) 'bio': formValues['bio'],
          };
          final res = await controller.submitSection(payload);
          return res;
        },
        sections: [
          FormSection(
            title: 'Basic Details',
            description: 'Update your name, gender, birth date, and bio.',
            fields: [
              AppTextFieldConfig(
                name: 'name',
                label: 'Full Name',
                hintText: 'e.g. John Doe',
                isRequired: true,
                maxLength: 100,
                inputFormatters: [AppMasks.personName()],
                validator: FormBuilderValidators.minLength(
                  2,
                  errorText: 'Name must be at least 2 characters',
                  checkNullOrEmpty: false,
                ),
              ),
              AppDropdownFieldConfig<Gender>(
                name: 'gender',
                label: 'Gender',
                items: Gender.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
                isRequired: true,
              ),
              AppDateFieldConfig(
                name: 'dob',
                label: 'Date of Birth',
                isRequired: true,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              ),
              AppTextFieldConfig(
                name: 'bio',
                label: 'Bio',
                hintText: 'Brief summary about yourself',
                maxLines: 3,
                maxLength: 300,
              ),
            ],
          ),
        ],
      );
    });
  }
}
