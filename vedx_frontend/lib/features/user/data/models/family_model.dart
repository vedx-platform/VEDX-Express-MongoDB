import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/relation_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/qualification_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/occupation_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/income_range_enum.dart';

class FamilyMembershipModel {
  final String? name;
  final String? phone;
  final Relation? relation;
  final Qualification? qualification;
  final Occupation? occupation;
  final IncomeRange? income;

  const FamilyMembershipModel({
    this.name,
    this.phone,
    this.relation,
    this.qualification,
    this.occupation,
    this.income,
  });

  factory FamilyMembershipModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return FamilyMembershipModel(
      name: JsonUtils.getString(map, 'name'),
      phone: JsonUtils.getString(map, 'phone'),
      relation: Relation.fromValue(JsonUtils.getString(map, 'relation')),
      qualification: Qualification.fromValue(
        JsonUtils.getString(map, 'qualification'),
      ),
      occupation: Occupation.fromValue(JsonUtils.getString(map, 'occupation')),
      income: IncomeRange.fromValue(JsonUtils.getString(map, 'income')),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (relation != null) 'relation': relation!.value,
      if (qualification != null) 'qualification': qualification!.value,
      if (occupation != null) 'occupation': occupation!.value,
      if (income != null) 'income': income!.value,
    };
  }
}

class FamilyModel {
  final FamilyMembershipModel? father;
  final FamilyMembershipModel? mother;

  const FamilyModel({this.father, this.mother});

  factory FamilyModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);

    return FamilyModel(
      father: map['father'] != null
          ? FamilyMembershipModel.fromJson(map['father'])
          : null,
      mother: map['mother'] != null
          ? FamilyMembershipModel.fromJson(map['mother'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (father != null) 'father': father!.toJson(),
      if (mother != null) 'mother': mother!.toJson(),
    };
  }
}
