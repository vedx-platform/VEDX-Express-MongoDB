import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/relation_enum.dart';

class EmergencyContactModel {
  final String? name;
  final Relation? relation;
  final String? phone;
  final String? alternatePhone;

  const EmergencyContactModel({
    this.name,
    this.relation,
    this.phone,
    this.alternatePhone,
  });

  factory EmergencyContactModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return EmergencyContactModel(
      name: JsonUtils.getString(map, 'name'),
      relation: Relation.fromValue(JsonUtils.getString(map, 'relation')),
      phone: JsonUtils.getString(map, 'phone'),
      alternatePhone: JsonUtils.getString(map, 'alternatePhone'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (relation != null) 'relation': relation!.value,
      if (phone != null) 'phone': phone,
      if (alternatePhone != null) 'alternatePhone': alternatePhone,
    };
  }
}
