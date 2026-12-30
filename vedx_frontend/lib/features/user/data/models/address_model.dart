import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class AddressModel {
  final String? line;
  final String? landmark;
  final String? city;
  final DistrictEnum? district;
  final StateEnum? state;
  final CountryEnum? country;
  final String? pincode;

  const AddressModel({
    this.line,
    this.landmark,
    this.city,
    this.district,
    this.state,
    this.country,
    this.pincode,
  });

  factory AddressModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return AddressModel(
      line:
          JsonUtils.getString(map, 'line') ?? JsonUtils.getString(map, 'line1'),
      landmark: JsonUtils.getString(map, 'landmark'),
      city: JsonUtils.getString(map, 'city'),
      district: DistrictEnum.fromValue(JsonUtils.getString(map, 'district')),
      state: StateEnum.fromValue(JsonUtils.getString(map, 'state')),
      country: CountryEnum.fromValue(JsonUtils.getString(map, 'country')),
      pincode: JsonUtils.getString(map, 'pincode'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (line != null) 'line': line,
      if (landmark != null) 'landmark': landmark,
      if (city != null) 'city': city,
      if (district != null) 'district': district!.value,
      if (state != null) 'state': state!.value,
      if (country != null) 'country': country!.value,
      if (pincode != null) 'pincode': pincode,
    };
  }
}

class UserAddressesModel {
  final AddressModel? current;
  final AddressModel? permanent;

  const UserAddressesModel({this.current, this.permanent});

  factory UserAddressesModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return UserAddressesModel(
      current: map['current'] != null
          ? AddressModel.fromJson(map['current'])
          : null,
      permanent: map['permanent'] != null
          ? AddressModel.fromJson(map['permanent'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (current != null) 'current': current!.toJson(),
      if (permanent != null) 'permanent': permanent!.toJson(),
    };
  }
}
