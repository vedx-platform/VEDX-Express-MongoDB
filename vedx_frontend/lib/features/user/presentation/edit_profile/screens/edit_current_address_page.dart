import 'package:flutter/material.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/features/user/data/models/address_model.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_controller.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/form/form_fields_config.dart';
import 'package:vedx_frontend/shared/form/form_section.dart';
import 'package:vedx_frontend/shared/utils/app_masks.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/generic_form_page.dart';

class EditCurrentAddressPage extends GetView<EditProfileController> {
  const EditCurrentAddressPage({super.key});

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

      final curr = u.address?.current;
      final perm = u.address?.permanent;

      final initialValues = {
        'address.current.line': curr?.line ?? '',
        'address.current.landmark': curr?.landmark ?? '',
        'address.current.city': curr?.city ?? '',
        'address.current.district': curr?.district,
        'address.current.state': curr?.state,
        'address.current.country': curr?.country ?? CountryEnum.india,
        'address.current.pincode': curr?.pincode ?? '',
      };

      return AppGenericFormPage(
        title: 'Edit Current Address',
        initialValues: initialValues,
        onValuesChanged: (values, setValue) {
          final selectedState =
              JsonUtils.resolveNested(values, 'address.current.state')
                  as StateEnum?;
          final selectedDistrict =
              JsonUtils.resolveNested(values, 'address.current.district')
                  as DistrictEnum?;
          if (selectedState != null && selectedDistrict != null) {
            final validDistricts = DistrictEnum.getDistrictsForState(
              selectedState,
            );
            if (!validDistricts.contains(selectedDistrict)) {
              setValue('address.current.district', null);
            }
          }
        },
        onSubmit: (formValues) async {
          dynamic g(String key) => JsonUtils.resolveNested(formValues, key);

          final districtVal = g('address.current.district');
          final stateVal = g('address.current.state');
          final countryVal = g('address.current.country');

          final lineStr = g('address.current.line')?.toString();
          final landmarkStr = g('address.current.landmark')?.toString();
          final cityStr = g('address.current.city')?.toString();
          final pincodeStr = g('address.current.pincode')?.toString();

          final currentAddress = AddressModel(
            line: lineStr != null && lineStr.trim().isNotEmpty
                ? lineStr.trim()
                : null,
            landmark: landmarkStr != null && landmarkStr.trim().isNotEmpty
                ? landmarkStr.trim()
                : null,
            city: cityStr != null && cityStr.trim().isNotEmpty
                ? cityStr.trim()
                : null,
            district: districtVal is DistrictEnum
                ? districtVal
                : (districtVal is String
                      ? DistrictEnum.fromValue(districtVal)
                      : null),
            state: stateVal is StateEnum
                ? stateVal
                : (stateVal is String ? StateEnum.fromValue(stateVal) : null),
            country: countryVal is CountryEnum
                ? countryVal
                : (countryVal is String
                      ? CountryEnum.fromValue(countryVal)
                      : null),
            pincode: pincodeStr != null && pincodeStr.trim().isNotEmpty
                ? pincodeStr.trim()
                : null,
          );

          final currentJson = currentAddress.toJson();
          final addressPayload = {
            if (currentJson.isNotEmpty) 'current': currentJson,
            if (perm != null) 'permanent': perm.toJson(),
          };
          final res = await controller.submitSection({
            'address': addressPayload,
          });

          return res;
        },
        sections: [
          FormSection(
            title: 'Current Address',
            description: 'Where you currently reside.',
            prefix: 'address.current',
            fields: [
              AppTextFieldConfig(
                name: 'line',
                label: 'Address Line',
                hintText: 'House/Flat No., Street Name, Area',
                maxLength: 150,
              ),
              AppTextFieldConfig(
                name: 'landmark',
                label: 'Landmark',
                hintText: 'Nearby landmark',
                maxLength: 100,
              ),
              AppTextFieldConfig(
                name: 'city',
                label: 'City',
                hintText: 'City name',
                maxLength: 100,
              ),
              AppDropdownFieldConfig<CountryEnum>(
                name: 'country',
                label: 'Country',
                items: CountryEnum.values,
                labelBuilder: (item) => item.label,
                leadingBuilder: (item) => Icons.public,
              ),
              AppDropdownFieldConfig<StateEnum>(
                name: 'state',
                label: 'State',
                itemsBuilder: (values) => StateEnum.getStatesForCountry(
                  values['address.current.country'] as CountryEnum? ?? CountryEnum.india,
                ),
                labelBuilder: (item) => item.label,
                leadingBuilder: (item) => Icons.map_outlined,
              ),
              AppDropdownFieldConfig<DistrictEnum>(
                name: 'district',
                label: 'District',
                itemsBuilder: (values) => DistrictEnum.getDistrictsForState(
                  values['address.current.state'] as StateEnum?,
                ),
                labelBuilder: (item) => item.label,
                leadingBuilder: (item) => Icons.location_city_outlined,
              ),
              AppTextFieldConfig(
                name: 'pincode',
                label: 'Pincode',
                hintText: '6-digit postal code',
                keyboardType: TextInputType.number,
                inputFormatters: [AppMasks.pincode()],
                validator: FormBuilderValidators.numeric(
                  errorText: 'Pincode must be numbers only',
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
