import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/data/enums/allergy_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/blood_group_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/caste_category_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/language_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/marital_status_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/nationality_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/religion_enum.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditPersonalPage extends GetView<EditProfileController> {
  const EditPersonalPage({super.key});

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

      final p = u.personal;
      final initialValues = {
        'maritalStatus': p?.maritalStatus,
        'nationality': p?.nationality ?? Nationality.indian,
        'religion': p?.religion != null
            ? ReligionEnum.fromValue(p!.religion)
            : null,
        'category': p?.category,
        'bloodGroup': p?.bloodGroup,
        'disability': p?.disability ?? false,
        'languages': p?.languages ?? <Language>[],
        'allergies': p?.allergies ?? <Allergy>[],
      };

      return AppGenericFormPage(
        title: 'Edit Personal Info',
        initialValues: initialValues,
        onSubmit: (formValues) async {
          final ms = formValues['maritalStatus'];
          final nat = formValues['nationality'];
          final rel = formValues['religion'];
          final cat = formValues['category'];
          final bg = formValues['bloodGroup'];
          final langs = formValues['languages'];
          final alls = formValues['allergies'];

          final personalPayload = {
            if (ms != null)
              'maritalStatus': ms is MaritalStatus ? ms.value : ms,
            if (nat != null)
              'nationality': nat is Nationality ? nat.value : nat,
            if (rel != null) 'religion': rel is ReligionEnum ? rel.value : rel,
            if (cat != null) 'category': cat is CasteCategory ? cat.value : cat,
            if (bg != null) 'bloodGroup': bg is BloodGroup ? bg.value : bg,
            'disability': formValues['disability'] ?? false,
            if (langs != null)
              'languages': (langs as List)
                  .map((l) => l is Language ? l.value : l)
                  .toList(),
            if (alls != null)
              'allergies': (alls as List)
                  .map((a) => a is Allergy ? a.value : a)
                  .toList(),
          };
          final res = await controller.submitSection({
            'personal': personalPayload,
          });
          return res;
        },
        sections: [
          FormSection(
            title: 'Personal Information',
            description:
                'Update marital status, religion, caste, blood group, and language preferences.',
            fields: [
              AppDropdownFieldConfig<MaritalStatus>(
                name: 'maritalStatus',
                label: 'Marital Status',
                items: MaritalStatus.values,
                labelBuilder: (e) => e.label,
                descriptionBuilder: (e) => e.description,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<Nationality>(
                name: 'nationality',
                label: 'Nationality',
                items: Nationality.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<ReligionEnum>(
                name: 'religion',
                label: 'Religion',
                items: ReligionEnum.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<CasteCategory>(
                name: 'category',
                label: 'Caste Category',
                items: CasteCategory.values,
                labelBuilder: (e) => e.label,
                descriptionBuilder: (e) => e.description,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<BloodGroup>(
                name: 'bloodGroup',
                label: 'Blood Group',
                items: BloodGroup.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppSwitchFieldConfig(
                name: 'disability',
                label: 'Specially Abled / Disability',
              ),
              AppDropdownFieldConfig<Language>(
                name: 'languages',
                label: 'Languages Known',
                isMultiSelect: true,
                items: Language.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
              AppDropdownFieldConfig<Allergy>(
                name: 'allergies',
                label: 'Known Allergies',
                isMultiSelect: true,
                items: Allergy.values,
                labelBuilder: (e) => e.label,
                leadingBuilder: (e) => e.icon,
              ),
            ],
          ),
        ],
      );
    });
  }
}
