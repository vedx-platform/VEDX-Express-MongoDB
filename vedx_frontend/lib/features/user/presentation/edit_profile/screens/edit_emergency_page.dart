import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/data/enums/relation_enum.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditEmergencyPage extends GetView<EditProfileController> {
  const EditEmergencyPage({super.key});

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

      final e = u.emergency;

      final initialValues = {
        'emergency.name': e?.name ?? '',
        'emergency.relation': e?.relation ?? Relation.guardian,
        'emergency.phone': e?.phone ?? '',
        'emergency.alternatePhone': e?.alternatePhone ?? '',
      };

      return AppGenericFormPage(
        title: 'Edit Emergency Contact',
        initialValues: initialValues,
        onSubmit: (formValues) async {
          dynamic g(String key) => JsonUtils.resolveNested(formValues, key);

          final rel = g('emergency.relation');
          final nameStr = g('emergency.name')?.toString();
          final phoneStr = g('emergency.phone')?.toString();
          final altPhoneStr = g('emergency.alternatePhone')?.toString();

          final emergencyPayload = {
            'name': nameStr != null && nameStr.trim().isNotEmpty
                ? nameStr.trim()
                : null,
            'relation': rel is Relation ? rel.value : rel,
            'phone': phoneStr != null && phoneStr.trim().isNotEmpty
                ? phoneStr.trim()
                : null,
            'alternatePhone':
                altPhoneStr != null && altPhoneStr.trim().isNotEmpty
                ? altPhoneStr.trim()
                : null,
          };

          final res = await controller.submitSection({
            'emergency': emergencyPayload,
          });
          return res;
        },
        sections: [
          FormSection(
            title: 'Emergency Contact',
            description: 'Primary contact person during emergency situations.',
            prefix: 'emergency',
            fields: [
              AppTextFieldConfig(
                name: 'name',
                label: 'Contact Person Name',
                isRequired: true,
                maxLength: 100,
                inputFormatters: [AppMasks.personName()],
                validator: FormBuilderValidators.minLength(
                  2,
                  errorText: 'Name must be at least 2 characters',
                  checkNullOrEmpty: false,
                ),
              ),
              AppDropdownFieldConfig<Relation>(
                name: 'relation',
                label: 'Relation',
                isRequired: true,
                items: Relation.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppTextFieldConfig(
                name: 'phone',
                label: 'Phone Number',
                isRequired: true,
                keyboardType: TextInputType.phone,
                inputFormatters: [AppMasks.phone()],
                validator: FormBuilderValidators.numeric(
                  errorText: 'Phone number must contain digits only',
                  checkNullOrEmpty: false,
                ),
              ),
              AppTextFieldConfig(
                name: 'alternatePhone',
                label: 'Alternate Phone Number',
                keyboardType: TextInputType.phone,
                inputFormatters: [AppMasks.phone()],
                validator: FormBuilderValidators.numeric(
                  errorText: 'Alternate phone number must contain digits only',
                  checkNullOrEmpty: false,
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}
