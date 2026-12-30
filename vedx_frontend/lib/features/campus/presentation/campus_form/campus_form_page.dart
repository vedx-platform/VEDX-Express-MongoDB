import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_purpose.dart';
import 'package:vedx_frontend/features/campus/data/enums/campus_facility.dart';
import 'package:vedx_frontend/features/campus/data/enums/working_day.dart';
import 'package:vedx_frontend/features/campus/presentation/campus_form/campus_form_controller.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class CampusFormPage extends GetView<CampusFormController> {
  const CampusFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.loading.value ||
          (controller.isEdit && controller.campus.value == null)) {
        return const AppScaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      return AppGenericFormPage(
        title: controller.isEdit ? 'Edit Campus' : 'Create Campus',
        initialValues: _getInitialValues(),
        onValuesChanged: (values, setValue) {
          final selectedState = values['address.state'] as StateEnum?;
          final selectedDistrict = values['address.district'] as DistrictEnum?;
          if (selectedState != null && selectedDistrict != null) {
            final validDistricts = DistrictEnum.getDistrictsForState(
              selectedState,
            );
            if (!validDistricts.contains(selectedDistrict)) {
              setValue('address.district', null);
            }
          }
        },
        onSubmit: controller.submit,
        sections: _buildSections(),
      );
    });
  }

  Map<String, dynamic> _getInitialValues() {
    final values = controller.campus.value?.toFormMap() ?? {};
    if (!controller.isEdit &&
        !controller.hasSystemScope &&
        controller.currentOrganization.value != null) {
      values['organization'] = controller.currentOrganization.value;
    }
    return values;
  }

  List<FormSection> _buildSections() {
    return [
      /* ═══════════════════════════════════════════════════
         1. BASIC INFORMATION
         Required: name, code, organization
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Basic Information',
        description:
            'Set basic campus details, organization, status, and establishment year.',
        fields: [
          AppTextFieldConfig(
            name: 'name',
            label: 'Campus Name',
            hintText: 'e.g. Vasant Kunj Campus',
            isRequired: true,
            maxLength: 100,
            validator: FormBuilderValidators.minLength(
              2,
              errorText: 'Campus name must be at least 2 characters',
              checkNullOrEmpty: false,
            ),
          ),
          if (controller.isEdit)
            AppTextFieldConfig(
              name: 'code',
              label: 'Campus Code',
              hintText: 'e.g. DPS_VK_MAIN',
              isRequired: false,
              enabled: false,
            ),
          AppDropdownFieldConfig<OrganizationMiniModel>(
            name: 'organization',
            label: 'Organization',
            fetcher: controller.hasSystemScope
                ? controller.fetchOrganizations
                : null,
            items: controller.hasSystemScope
                ? null
                : (controller.currentOrganization.value != null
                      ? [controller.currentOrganization.value!]
                      : const []),
            labelBuilder: (e) => e.name,
            descriptionBuilder: (e) => 'Code: ${e.code}',
            leadingBuilder: (e) => e.logoUrl,
            isRequired: true,
            enabled: !controller.isEdit,
          ),

          AppDateFieldConfig(
            name: 'establishedAt',
            label: 'Established Date',
            hintText: 'Select establishment date',
            firstDate: DateTime(1800),
            lastDate: DateTime.now(),
          ),
        ],
      ),

      /* ═══════════════════════════════════════════════════
         2. MEDIA
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Media & Branding',
        description: 'Upload campus logo and image gallery.',
        fields: [
          AppFilePickerFieldConfig(
            name: 'logo',
            label: 'Campus Logo',
            purpose: FilePurpose.campusLogo,
            isMulti: false,
            isRequired: false,
          ),
          AppFilePickerFieldConfig(
            name: 'coverImages',
            label: 'Gallery / Cover Images',
            purpose: FilePurpose.campusCover,
            isMulti: true,
          ),
        ],
      ),

      /* ═══════════════════════════════════════════════════
         3. ADDRESS INFORMATION
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Address Information',
        description: 'Provide the physical location details of the campus.',
        prefix: 'address',
        fields: [
          AppTextFieldConfig(
            name: 'line',
            label: 'Address Line',
            hintText: 'e.g. 123 Main St, Near Park',
            isRequired: true,
            maxLength: 255,
          ),
          AppTextFieldConfig(
            name: 'landmark',
            label: 'Landmark',
            hintText: 'e.g. Opposite City Mall',
            maxLength: 100,
          ),
          AppTextFieldConfig(
            name: 'city',
            label: 'City',
            hintText: 'e.g. Springfield',
            isRequired: true,
            maxLength: 100,
          ),
          AppDropdownFieldConfig<CountryEnum>(
            name: 'country',
            label: 'Country',
            items: CountryEnum.values,
            labelBuilder: (e) => e.label,
            leadingBuilder: (e) => Icons.public,
          ),
          AppDropdownFieldConfig<StateEnum>(
            name: 'state',
            label: 'State',
            itemsBuilder: (values) => StateEnum.getStatesForCountry(
              values['address.country'] as CountryEnum? ??
                  CountryEnum.india,
            ),
            labelBuilder: (e) => e.label,
            leadingBuilder: (e) => Icons.map_outlined,
          ),
          AppDropdownFieldConfig<DistrictEnum>(
            name: 'district',
            label: 'District',
            itemsBuilder: (values) => DistrictEnum.getDistrictsForState(
              values['address.state'] as StateEnum?,
            ),
            labelBuilder: (e) => e.label,
            leadingBuilder: (e) => Icons.location_city_outlined,
          ),
          AppTextFieldConfig(
            name: 'pincode',
            label: 'Pincode',
            hintText: 'e.g. 110070',
            keyboardType: TextInputType.number,
            isRequired: true,
            inputFormatters: [AppMasks.pincode()],
            validator: FormBuilderValidators.numeric(
              errorText: 'Pincode must be numbers only',
              checkNullOrEmpty: false,
            ),
          ),
        ],
      ),

      /* ═══════════════════════════════════════════════════
         5. SCHEDULE CONFIGURATION
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Operational Schedule',
        description:
            'Set operational days, timings, shift structure, and assembly details.',
        prefix: 'schedule',
        fields: [
          AppDropdownFieldConfig<WorkingDay>(
            name: 'workingDays',
            label: 'Working Days',
            items: WorkingDay.values,
            labelBuilder: (e) => e.label,
            leadingBuilder: (e) => e.icon,
            isMultiSelect: true,
          ),
          AppTimeFieldConfig(
            name: 'startTime',
            label: 'School Start Time',
          ),
          AppTimeFieldConfig(
            name: 'endTime',
            label: 'School End Time',
          ),
          AppSwitchFieldConfig(
            name: 'hasAssembly',
            label: 'Daily Assembly Conducted',
          ),
          AppSwitchFieldConfig(
            name: 'isShiftBased',
            label: 'Operates in Multiple Shifts',
          ),
        ],
      ),

      /* ═══════════════════════════════════════════════════
         6. FACILITIES
      ═══════════════════════════════════════════════════ */
      FormSection(
        title: 'Infrastructure & Facilities',
        description:
            'Select available facilities and infrastructure on the campus.',
        fields: [
          AppDropdownFieldConfig<CampusFacility>(
            name: 'facilities',
            label: 'Select Campus Facilities',
            items: CampusFacility.values,
            labelBuilder: (e) => e.label,
            leadingBuilder: (e) => e.icon,
            isMultiSelect: true,
          ),
        ],
      ),
    ];
  }
}
