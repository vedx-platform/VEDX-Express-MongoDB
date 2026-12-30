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

class EditPermanentAddressPage extends GetView<EditProfileController> {
  const EditPermanentAddressPage({super.key});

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
        'address.permanent._syncAddress': false,
        'address.permanent.line': perm?.line ?? '',
        'address.permanent.landmark': perm?.landmark ?? '',
        'address.permanent.city': perm?.city ?? '',
        'address.permanent.district': perm?.district,
        'address.permanent.state': perm?.state,
        'address.permanent.country': perm?.country ?? CountryEnum.india,
        'address.permanent.pincode': perm?.pincode ?? '',
      };

      return AppGenericFormPage(
        title: 'Edit Permanent Address',
        initialValues: initialValues,
        onValuesChanged: (values, setValue) {
          if (values['address.permanent._syncAddress'] == true && curr != null) {
            setValue('address.permanent.line', curr.line ?? '');
            setValue('address.permanent.landmark', curr.landmark ?? '');
            setValue('address.permanent.city', curr.city ?? '');
            setValue('address.permanent.district', curr.district);
            setValue('address.permanent.state', curr.state);
            setValue(
              'address.permanent.country',
              curr.country ?? CountryEnum.india,
            );
            setValue('address.permanent.pincode', curr.pincode ?? '');
          } else {
            final selectedState =
                JsonUtils.resolveNested(values, 'address.permanent.state')
                    as StateEnum?;
            final selectedDistrict =
                JsonUtils.resolveNested(values, 'address.permanent.district')
                    as DistrictEnum?;
            if (selectedState != null && selectedDistrict != null) {
              final validDistricts = DistrictEnum.getDistrictsForState(
                selectedState,
              );
              if (!validDistricts.contains(selectedDistrict)) {
                setValue('address.permanent.district', null);
              }
            }
          }
        },
        onSubmit: (formValues) async {
          dynamic g(String key) => JsonUtils.resolveNested(formValues, key);

          final districtVal = g('address.permanent.district');
          final stateVal = g('address.permanent.state');
          final countryVal = g('address.permanent.country');

          final lineStr = g('address.permanent.line')?.toString();
          final landmarkStr = g('address.permanent.landmark')?.toString();
          final cityStr = g('address.permanent.city')?.toString();
          final pincodeStr = g('address.permanent.pincode')?.toString();

          final permanentAddress = AddressModel(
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

          final permanentJson = permanentAddress.toJson();
          final addressPayload = {
            if (curr != null) 'current': curr.toJson(),
            if (permanentJson.isNotEmpty) 'permanent': permanentJson,
          };
          final res = await controller.submitSection({
            'address': addressPayload,
          });
          return res;
        },
        sections: [
          FormSection(
            title: 'Permanent Address',
            description: 'Your permanent home address.',
            prefix: 'address.permanent',
            fields: [
              if (curr != null)
                AppSwitchFieldConfig(
                  name: '_syncAddress',
                  label: 'Copy details from Current Address',
                ),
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
                  values['address.permanent.country'] as CountryEnum? ?? CountryEnum.india,
                ),
                labelBuilder: (item) => item.label,
                leadingBuilder: (item) => Icons.map_outlined,
              ),
              AppDropdownFieldConfig<DistrictEnum>(
                name: 'district',
                label: 'District',
                itemsBuilder: (values) => DistrictEnum.getDistrictsForState(
                  values['address.permanent.state'] as StateEnum?,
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
