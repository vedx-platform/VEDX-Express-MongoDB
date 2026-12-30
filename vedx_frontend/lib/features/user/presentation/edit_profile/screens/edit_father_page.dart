import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/data/enums/income_range_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/occupation_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/qualification_enum.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditFatherPage extends GetView<EditProfileController> {
  const EditFatherPage({super.key});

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

      final f = u.family;

      final initialValues = {
        'family.father.name': f?.father?.name ?? '',
        'family.father.phone': f?.father?.phone ?? '',
        'family.father.qualification': f?.father?.qualification,
        'family.father.occupation': f?.father?.occupation,
        'family.father.income': f?.father?.income,
      };

      return AppGenericFormPage(
        title: "Edit Father's Details",
        initialValues: initialValues,
        onSubmit: (formValues) async {
          dynamic g(String key) => JsonUtils.resolveNested(formValues, key);

          final qual = g('family.father.qualification');
          final occ = g('family.father.occupation');
          final inc = g('family.father.income');
          final nameStr = g('family.father.name')?.toString();
          final phoneStr = g('family.father.phone')?.toString();

          final fatherData = JsonUtils.removeNulls({
            'name': nameStr != null && nameStr.trim().isNotEmpty
                ? nameStr.trim()
                : null,
            'phone': phoneStr != null && phoneStr.trim().isNotEmpty
                ? phoneStr.trim()
                : null,
            'relation': 'FATHER',
            'qualification': qual is Qualification ? qual.value : qual,
            'occupation': occ is Occupation ? occ.value : occ,
            'income': inc is IncomeRange ? inc.value : inc,
          });

          final familyPayload = {
            'father': fatherData,
            if (f?.mother != null) 'mother': f!.mother!.toJson(),
          };

          final res = await controller.submitSection({'family': familyPayload});

          return res;
        },
        sections: [
          FormSection(
            title: 'Father Details',
            description:
                'Father name, contact, qualification, occupation, and annual income.',
            fields: [
              AppTextFieldConfig(
                name: 'family.father.name',
                label: 'Father Full Name',
                maxLength: 100,
                inputFormatters: [AppMasks.personName()],
                validator: FormBuilderValidators.minLength(
                  2,
                  errorText: 'Name must be at least 2 characters',
                  checkNullOrEmpty: false,
                ),
              ),
              AppTextFieldConfig(
                name: 'family.father.phone',
                label: 'Father Phone',
                keyboardType: TextInputType.phone,
                inputFormatters: [AppMasks.phone()],
                validator: FormBuilderValidators.numeric(
                  errorText: 'Phone number must contain digits only',
                  checkNullOrEmpty: false,
                ),
              ),
              AppDropdownFieldConfig<Qualification>(
                name: 'family.father.qualification',
                label: 'Qualification',
                items: Qualification.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<Occupation>(
                name: 'family.father.occupation',
                label: 'Occupation',
                items: Occupation.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<IncomeRange>(
                name: 'family.father.income',
                label: 'Annual Income',
                items: IncomeRange.values,
                labelBuilder: (e) => e.label,
                descriptionBuilder: (e) => e.description,
                leadingBuilder: (e) => e.icon,
              ),
            ],
          ),
        ],
      );
    });
  }
}
