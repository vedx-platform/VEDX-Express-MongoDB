import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/education_level_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/score_type_enum.dart';

class UserEducationModel {
  final String id;
  final EducationLevel level;
  final String institutionName;
  final String? boardOrUniversity;
  final String? course;
  final String? specialization;
  final String? enrollmentNumber;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCurrent;
  final ScoreType scoreType;
  final String? score;
  final String? documentId;

  const UserEducationModel({
    required this.id,
    required this.level,
    required this.institutionName,
    this.boardOrUniversity,
    this.course,
    this.specialization,
    this.enrollmentNumber,
    required this.startDate,
    this.endDate,
    this.isCurrent = false,
    required this.scoreType,
    this.score,
    this.documentId,
  });

  factory UserEducationModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return UserEducationModel(
      id:
          JsonUtils.getString(map, 'id') ??
          JsonUtils.getString(map, '_id') ??
          '',
      level:
          EducationLevel.fromValue(JsonUtils.getString(map, 'level')) ??
          EducationLevel.other,
      institutionName: JsonUtils.getString(map, 'institutionName') ?? '',
      boardOrUniversity: JsonUtils.getString(map, 'boardOrUniversity'),
      course: JsonUtils.getString(map, 'course'),
      specialization: JsonUtils.getString(map, 'specialization'),
      enrollmentNumber: JsonUtils.getString(map, 'enrollmentNumber'),
      startDate: JsonUtils.getDateTime(map, 'startDate') ?? DateTime.now(),
      endDate: JsonUtils.getDateTime(map, 'endDate'),
      isCurrent: JsonUtils.getBool(map, 'isCurrent'),
      scoreType: ScoreType.fromValue(JsonUtils.getString(map, 'scoreType')),
      score: JsonUtils.getString(map, 'score'),
      documentId: JsonUtils.getString(map, 'documentId'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'level': level.value,
      'institutionName': institutionName,
      if (boardOrUniversity != null) 'boardOrUniversity': boardOrUniversity,
      if (course != null) 'course': course,
      if (specialization != null) 'specialization': specialization,
      if (enrollmentNumber != null) 'enrollmentNumber': enrollmentNumber,
      'startDate': startDate.toIso8601String(),
      if (endDate != null) 'endDate': endDate!.toIso8601String(),
      'isCurrent': isCurrent,
      'scoreType': scoreType.value,
      if (score != null) 'score': score,
      if (documentId != null) 'documentId': documentId,
    };
  }
}
