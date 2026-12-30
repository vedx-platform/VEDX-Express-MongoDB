import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/marital_status_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/nationality_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/blood_group_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/language_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/caste_category_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/allergy_enum.dart';

class PersonalModel {
  final MaritalStatus? maritalStatus;
  final Nationality? nationality;
  final String? religion;
  final CasteCategory? category;
  final BloodGroup? bloodGroup;
  final bool disability;
  final List<Language>? languages;
  final double? height;
  final double? weight;
  final List<Allergy>? allergies;

  const PersonalModel({
    this.maritalStatus,
    this.nationality,
    this.religion,
    this.category,
    this.bloodGroup,
    this.disability = false,
    this.languages,
    this.height,
    this.weight,
    this.allergies,
  });

  factory PersonalModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return PersonalModel(
      maritalStatus: MaritalStatus.fromValue(
        JsonUtils.getString(map, 'maritalStatus'),
      ),
      nationality: Nationality.fromValue(
        JsonUtils.getString(map, 'nationality'),
      ),
      religion: JsonUtils.getString(map, 'religion'),
      category: CasteCategory.fromValue(JsonUtils.getString(map, 'category')),
      bloodGroup: BloodGroup.fromValue(JsonUtils.getString(map, 'bloodGroup')),
      disability: JsonUtils.getBool(map, 'disability'),
      languages: JsonUtils.toList<String>(
        map,
        'languages',
      ).map((e) => Language.fromValue(e)).toList(),
      height: JsonUtils.getDouble(map, 'height'),
      weight: JsonUtils.getDouble(map, 'weight'),
      allergies: JsonUtils.toList<String>(
        map,
        'allergies',
      ).map((e) => Allergy.fromValue(e)).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (maritalStatus != null) 'maritalStatus': maritalStatus!.value,
      if (nationality != null) 'nationality': nationality!.value,
      if (religion != null) 'religion': religion,
      if (category != null) 'category': category!.value,
      if (bloodGroup != null) 'bloodGroup': bloodGroup!.value,
      'disability': disability,
      if (languages != null)
        'languages': languages!.map((e) => e.value).toList(),
      if (height != null) 'height': height,
      if (weight != null) 'weight': weight,
      if (allergies != null)
        'allergies': allergies!.map((e) => e.value).toList(),
    };
  }
}
