import 'package:vedx_frontend/features/user/data/enums/allergy_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/blood_group_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/caste_category_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/country_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/district_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/enums/income_range_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/language_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/marital_status_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/nationality_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/occupation_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/qualification_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/relation_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/religion_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/state_enum.dart';
import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_full_model.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class UserFormMapper {
  /// Converts a user full model to a flattened Map for AppGenericFormPage
  static Map<String, dynamic> toForm(UserFullModel? model) {
    if (model == null) return {};

    return {
      'name': model.name,
      'username': model.username,
      'gender': model.gender,
      'dob': model.dob,
      'bio': model.bio,
      'isPrivate': model.isPrivate,

      // Personal Information
      'personal.maritalStatus': model.personal?.maritalStatus,
      'personal.nationality': model.personal?.nationality ?? Nationality.indian,
      'personal.religion': model.personal?.religion != null
          ? ReligionEnum.fromValue(model.personal!.religion)
          : null,
      'personal.category': model.personal?.category,
      'personal.bloodGroup': model.personal?.bloodGroup,
      'personal.disability': model.personal?.disability ?? false,
      'personal.languages': model.personal?.languages ?? [],
      'personal.height': model.personal?.height,
      'personal.weight': model.personal?.weight,
      'personal.allergies': model.personal?.allergies,

      // Emergency Contact
      'emergency.name': model.emergency?.name,
      'emergency.relation': model.emergency?.relation,
      'emergency.phone': model.emergency?.phone,
      'emergency.alternatePhone': model.emergency?.alternatePhone,

      // Current Address
      'address.current.line': model.address?.current?.line,
      'address.current.landmark': model.address?.current?.landmark,
      'address.current.city': model.address?.current?.city,
      'address.current.district': model.address?.current?.district,
      'address.current.state': model.address?.current?.state,
      'address.current.country':
          model.address?.current?.country ?? CountryEnum.india,
      'address.current.pincode': model.address?.current?.pincode,

      // Permanent Address
      'address.permanent.line': model.address?.permanent?.line,
      'address.permanent.landmark': model.address?.permanent?.landmark,
      'address.permanent.city': model.address?.permanent?.city,
      'address.permanent.district': model.address?.permanent?.district,
      'address.permanent.state': model.address?.permanent?.state,
      'address.permanent.country':
          model.address?.permanent?.country ?? CountryEnum.india,
      'address.permanent.pincode': model.address?.permanent?.pincode,

      // Family details
      'family.father.name': model.family?.father?.name,
      'family.father.phone': model.family?.father?.phone,
      'family.father.relation':
          model.family?.father?.relation ?? Relation.father,
      'family.father.qualification': model.family?.father?.qualification,
      'family.father.occupation': model.family?.father?.occupation,
      'family.father.income': model.family?.father?.income,

      'family.mother.name': model.family?.mother?.name,
      'family.mother.phone': model.family?.mother?.phone,
      'family.mother.relation':
          model.family?.mother?.relation ?? Relation.mother,
      'family.mother.qualification': model.family?.mother?.qualification,
      'family.mother.occupation': model.family?.mother?.occupation,
      'family.mother.income': model.family?.mother?.income,

      // Skills & Education
      'skills': (model.skills ?? []).join(', '),
      'education': model.education ?? [],
    };
  }

  /// Converts flattened form values to a nested Map structured for the Backend API
  static Map<String, dynamic> toApiJson(Map<String, dynamic> form) {
    dynamic g(String key) => JsonUtils.resolveNested(form, key);

    dynamic mapAddress(String prefix) {
      final line = g('$prefix.line') ?? g('$prefix.line1');
      final city = g('$prefix.city');
      final pincode = g('$prefix.pincode');

      if ((line == null || line.toString().isEmpty) &&
          (city == null || city.toString().isEmpty) &&
          (pincode == null || pincode.toString().isEmpty)) {
        return null;
      }

      return {
        'line': line,
        'landmark': g('$prefix.landmark'),
        'city': city,
        'district': g('$prefix.district') is DistrictEnum
            ? (g('$prefix.district') as DistrictEnum).value
            : g('$prefix.district'),
        'state': g('$prefix.state') is StateEnum
            ? (g('$prefix.state') as StateEnum).value
            : g('$prefix.state'),
        'country': g('$prefix.country') is CountryEnum
            ? (g('$prefix.country') as CountryEnum).value
            : g('$prefix.country'),
        'pincode': pincode,
      };
    }

    dynamic mapFamilyMembership(String prefix) {
      final name = g('$prefix.name');
      if (name == null || (name as String).isEmpty) return null;

      return {
        'name': name,
        'phone': g('$prefix.phone'),
        'relation': g('$prefix.relation') is Relation
            ? (g('$prefix.relation') as Relation).value
            : g('$prefix.relation'),
        'qualification': g('$prefix.qualification') is Qualification
            ? (g('$prefix.qualification') as Qualification).value
            : g('$prefix.qualification'),
        'occupation': g('$prefix.occupation') is Occupation
            ? (g('$prefix.occupation') as Occupation).value
            : g('$prefix.occupation'),
        'income': g('$prefix.income') is IncomeRange
            ? (g('$prefix.income') as IncomeRange).value
            : g('$prefix.income'),
      };
    }

    final languages = g('personal.languages');
    final formattedLanguages = languages is List
        ? languages.map((e) => e is Language ? e.value : e.toString()).toList()
        : null;

    final allergies = g('personal.allergies');
    final formattedAllergies = allergies is List
        ? allergies.map((e) => e is Allergy ? e.value : e.toString()).toList()
        : null;

    final skillsVal = form['skills'];
    final List<String> formattedSkills = skillsVal is String
        ? skillsVal
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : (skillsVal is List ? skillsVal.cast<String>() : []);

    final educationVal = form['education'];
    final List<Map<String, dynamic>> formattedEducation = educationVal is List
        ? educationVal.map((e) {
            final Map<String, dynamic> map = e is UserEducationModel
                ? e.toJson()
                : Map<String, dynamic>.from(e as Map);
            final idVal = map['id'] ?? map['_id'];
            map.remove('id');
            map.remove('_id');
            if (idVal != null && idVal.toString().isNotEmpty) {
              map['_id'] = idVal.toString();
            }
            return map;
          }).toList()
        : [];

    final dob = g('dob');
    final formattedDob = dob is DateTime
        ? dob.toIso8601String()
        : dob?.toString();

    // Map emergency contact - must be skipped entirely if name is empty to avoid Joi required errors
    final emergencyName = g('emergency.name');
    final emergencyRelation = g('emergency.relation');
    final emergencyPhone = g('emergency.phone');

    final Map<String, dynamic>? emergencyPayload =
        (emergencyName != null && emergencyName.toString().isNotEmpty)
        ? {
            'name': emergencyName,
            'relation': emergencyRelation is Relation
                ? emergencyRelation.value
                : emergencyRelation,
            'phone': emergencyPhone,
            'alternatePhone': g('emergency.alternatePhone'),
          }
        : null;

    return JsonUtils.removeNulls({
      'name': form['name'],
      'username': form['username'],
      'gender': form['gender'] is Gender
          ? (form['gender'] as Gender).value
          : form['gender'],
      'dob': formattedDob,
      'bio': form['bio'],
      'isPrivate': form['isPrivate'],
      'personal': {
        'maritalStatus': g('personal.maritalStatus') is MaritalStatus
            ? (g('personal.maritalStatus') as MaritalStatus).value
            : g('personal.maritalStatus'),
        'nationality': g('personal.nationality') is Nationality
            ? (g('personal.nationality') as Nationality).value
            : g('personal.nationality'),
        'religion': g('personal.religion') is ReligionEnum
            ? (g('personal.religion') as ReligionEnum).value
            : g('personal.religion'),
        'category': g('personal.category') is CasteCategory
            ? (g('personal.category') as CasteCategory).value
            : g('personal.category'),
        'bloodGroup': g('personal.bloodGroup') is BloodGroup
            ? (g('personal.bloodGroup') as BloodGroup).value
            : g('personal.bloodGroup'),
        'disability': JsonUtils.getBool(form, 'personal.disability'),
        'languages': formattedLanguages,
        'height': JsonUtils.getDouble(form, 'personal.height'),
        'weight': JsonUtils.getDouble(form, 'personal.weight'),
        'allergies': formattedAllergies,
      },
      'emergency': emergencyPayload,
      'address': {
        'current': mapAddress('address.current'),
        'permanent': mapAddress('address.permanent'),
      },
      'family': {
        'father': mapFamilyMembership('family.father'),
        'mother': mapFamilyMembership('family.mother'),
      },
      'skills': formattedSkills,
      'education': formattedEducation,
    });
  }
}
