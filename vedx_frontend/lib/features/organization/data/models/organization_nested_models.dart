import 'package:vedx_frontend/shared/enums/attendance_type_enum.dart';
import 'package:vedx_frontend/shared/enums/grading_system_enum.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_status.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_visibility.dart';
import 'package:vedx_frontend/core/files/domain/enums/file_extension.dart';
import 'package:vedx_frontend/core/files/domain/models/file_model.dart';
import 'package:vedx_frontend/features/organization/data/enums/attendance_mode_enum.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

// ---------------------------------------------------------------------------
// BrandingThemeMode
// ---------------------------------------------------------------------------
enum BrandingThemeMode {
  light(value: 'light', label: 'Light'),
  dark(value: 'dark', label: 'Dark'),
  system(value: 'system', label: 'System');

  final String value;
  final String label;

  const BrandingThemeMode({required this.value, required this.label});

  static BrandingThemeMode fromValue(String? v) {
    return BrandingThemeMode.values.firstWhere(
      (e) => e.value == v || e.name.toLowerCase() == v?.toLowerCase(),
      orElse: () => BrandingThemeMode.light,
    );
  }
}

// ---------------------------------------------------------------------------
// BrandingModel
// ---------------------------------------------------------------------------
class BrandingModel {
  final String? tagline;
  final FileModel? logo;
  final List<FileModel> coverImages;
  final String? primaryColor;
  final String? fontFamily;
  final BrandingThemeMode themeMode;

  const BrandingModel({
    this.tagline,
    this.logo,
    this.coverImages = const [],
    this.primaryColor,
    this.fontFamily,
    this.themeMode = BrandingThemeMode.light,
  });

  factory BrandingModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    // Parse logo safely by prioritizing logoId as the ID, and logoUrl as the URL
    final logoId = m['logoId'];
    final logoUrl = m['logoUrl'];
    FileModel? parsedLogo;

    if (logoId != null && logoId.toString().isNotEmpty) {
      parsedLogo = FileModel(
        id: logoId.toString(),
        extension: FileExtension.unknown,
        visibility: FileVisibility.public,
        status: FileStatus.uploaded,
        url: logoUrl?.toString() ?? '',
      );
    } else if (logoUrl != null && logoUrl.toString().isNotEmpty) {
      parsedLogo = FileModel.fromAny(logoUrl);
    } else if (m['logo'] != null) {
      parsedLogo = FileModel.fromAny(m['logo']);
    }

    // Parse cover images safely by zipping coverIds and coverUrls
    final coverIds = m['coverIds'] as List?;
    final coverUrls = m['coverUrls'] as List?;
    final List<FileModel> parsedCovers = [];

    if (coverIds != null && coverIds.isNotEmpty) {
      for (int i = 0; i < coverIds.length; i++) {
        final id = coverIds[i].toString();
        final url = (coverUrls != null && i < coverUrls.length)
            ? coverUrls[i].toString()
            : '';
        parsedCovers.add(
          FileModel(
            id: id,
            extension: FileExtension.unknown,
            visibility: FileVisibility.public,
            status: FileStatus.uploaded,
            url: url,
          ),
        );
      }
    } else if (m['coverImages'] != null) {
      parsedCovers.addAll(FileModel.listFrom(m['coverImages']));
    }

    return BrandingModel(
      tagline: m['tagline'],
      logo: parsedLogo,
      coverImages: parsedCovers,
      primaryColor: m['primaryColor'],
      fontFamily: m['fontFamily'],
      themeMode: BrandingThemeMode.fromValue(m['themeMode']),
    );
  }

  Map<String, dynamic> toJson() => JsonUtils.removeNulls({
    'tagline': tagline,
    'logoId': logo?.id,
    'coverIds': coverImages.isEmpty
        ? null
        : coverImages.map((e) => e.id).toList(),
    'primaryColor': primaryColor,
    'fontFamily': fontFamily,
    'themeMode': themeMode.value,
  });
}

// ---------------------------------------------------------------------------
// AttendanceSettingsModel
// ---------------------------------------------------------------------------
class AttendanceSettingsModel {
  final List<AttendanceMode> mode;
  final AttendanceType type;
  final bool requireLocationVerification;
  final bool requireFaceVerification;
  final int lateAfterMinutes;
  final int minimumAttendancePercentage;
  final int autoAbsentAfterMinutes;
  final int attendanceEditWindowHours;

  const AttendanceSettingsModel({
    this.mode = const [AttendanceMode.manual],
    this.type = AttendanceType.daily,
    this.requireLocationVerification = false,
    this.requireFaceVerification = false,
    this.lateAfterMinutes = 15,
    this.minimumAttendancePercentage = 75,
    this.autoAbsentAfterMinutes = 30,
    this.attendanceEditWindowHours = 24,
  });

  factory AttendanceSettingsModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    final rawModes = m['mode'] as List?;
    return AttendanceSettingsModel(
      mode:
          rawModes
              ?.map((e) => AttendanceMode.fromValue(e?.toString()))
              .toList() ??
          const [AttendanceMode.manual],
      type: AttendanceType.fromValue(m['type']),
      requireLocationVerification: m['requireLocationVerification'] ?? false,
      requireFaceVerification: m['requireFaceVerification'] ?? false,
      lateAfterMinutes: JsonUtils.getInt(m, 'lateAfterMinutes') ?? 15,
      minimumAttendancePercentage:
          JsonUtils.getInt(m, 'minimumAttendancePercentage') ?? 75,
      autoAbsentAfterMinutes:
          JsonUtils.getInt(m, 'autoAbsentAfterMinutes') ?? 30,
      attendanceEditWindowHours:
          JsonUtils.getInt(m, 'attendanceEditWindowHours') ?? 24,
    );
  }

  Map<String, dynamic> toJson() => {
    'mode': mode.map((e) => e.value).toList(),
    'type': type.value,
    'requireLocationVerification': requireLocationVerification,
    'requireFaceVerification': requireFaceVerification,
    'lateAfterMinutes': lateAfterMinutes,
    'minimumAttendancePercentage': minimumAttendancePercentage,
    'autoAbsentAfterMinutes': autoAbsentAfterMinutes,
    'attendanceEditWindowHours': attendanceEditWindowHours,
  };
}

// ---------------------------------------------------------------------------
// GradeScaleItemModel
// ---------------------------------------------------------------------------
class GradeScaleItemModel {
  final String grade;
  final int min;
  final int max;
  final num? gradePoint;
  final String? remarks;

  const GradeScaleItemModel({
    required this.grade,
    required this.min,
    required this.max,
    this.gradePoint,
    this.remarks,
  });

  factory GradeScaleItemModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return GradeScaleItemModel(
      grade: JsonUtils.getString(m, 'grade') ?? '',
      min: JsonUtils.getInt(m, 'min') ?? 0,
      max: JsonUtils.getInt(m, 'max') ?? 100,
      gradePoint: m['gradePoint'] is num ? m['gradePoint'] as num : null,
      remarks: m['remarks'],
    );
  }

  Map<String, dynamic> toJson() => JsonUtils.removeNulls({
    'grade': grade,
    'min': min,
    'max': max,
    'gradePoint': gradePoint,
    'remarks': remarks,
  });
}

// ---------------------------------------------------------------------------
// GradingSystemModel
// ---------------------------------------------------------------------------
class GradingSystemModel {
  final GradingSystem gradingType;
  final int passingMarks;
  final List<GradeScaleItemModel> gradeScale;

  const GradingSystemModel({
    this.gradingType = GradingSystem.percentage,
    this.passingMarks = 33,
    this.gradeScale = const [],
  });

  factory GradingSystemModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    final rawScale = m['gradeScale'] as List?;
    return GradingSystemModel(
      gradingType: GradingSystem.fromValue(m['gradingType']),
      passingMarks: JsonUtils.getInt(m, 'passingMarks') ?? 33,
      gradeScale:
          rawScale?.map((e) => GradeScaleItemModel.fromJson(e)).toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
    'gradingType': gradingType.value,
    'passingMarks': passingMarks,
    'gradeScale': gradeScale.map((e) => e.toJson()).toList(),
  };
}

// ---------------------------------------------------------------------------
// OrganizationStatisticsModel
// ---------------------------------------------------------------------------
class OrganizationStatisticsModel {
  final int totalMemberships;
  final int totalStudents;
  final int totalTeachers;
  final int totalStaff;
  final int totalAlumni;
  final int activeMemberships;
  final int inactiveMemberships;
  final int suspendedMemberships;
  final int totalCampuses;
  final int activeCampuses;
  final num annualRevenue;
  final num annualExpenses;
  final num totalFeesCollected;
  final num pendingFees;
  final num averageAttendanceRate;
  final num satisfactionScore;
  final int feedbackCount;

  const OrganizationStatisticsModel({
    this.totalMemberships = 0,
    this.totalStudents = 0,
    this.totalTeachers = 0,
    this.totalStaff = 0,
    this.totalAlumni = 0,
    this.activeMemberships = 0,
    this.inactiveMemberships = 0,
    this.suspendedMemberships = 0,
    this.totalCampuses = 0,
    this.activeCampuses = 0,
    this.annualRevenue = 0,
    this.annualExpenses = 0,
    this.totalFeesCollected = 0,
    this.pendingFees = 0,
    this.averageAttendanceRate = 0,
    this.satisfactionScore = 0,
    this.feedbackCount = 0,
  });

  factory OrganizationStatisticsModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);
    return OrganizationStatisticsModel(
      totalMemberships: JsonUtils.getInt(m, 'totalMemberships') ?? 0,
      totalStudents: JsonUtils.getInt(m, 'totalStudents') ?? 0,
      totalTeachers: JsonUtils.getInt(m, 'totalTeachers') ?? 0,
      totalStaff: JsonUtils.getInt(m, 'totalStaff') ?? 0,
      totalAlumni: JsonUtils.getInt(m, 'totalAlumni') ?? 0,
      activeMemberships: JsonUtils.getInt(m, 'activeMemberships') ?? 0,
      inactiveMemberships: JsonUtils.getInt(m, 'inactiveMemberships') ?? 0,
      suspendedMemberships: JsonUtils.getInt(m, 'suspendedMemberships') ?? 0,
      totalCampuses: JsonUtils.getInt(m, 'totalCampuses') ?? 0,
      activeCampuses: JsonUtils.getInt(m, 'activeCampuses') ?? 0,
      annualRevenue: m['annualRevenue'] ?? 0,
      annualExpenses: m['annualExpenses'] ?? 0,
      totalFeesCollected: m['totalFeesCollected'] ?? 0,
      pendingFees: m['pendingFees'] ?? 0,
      averageAttendanceRate: m['averageAttendanceRate'] ?? 0,
      satisfactionScore: m['satisfactionScore'] ?? 0,
      feedbackCount: JsonUtils.getInt(m, 'feedbackCount') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'totalMemberships': totalMemberships,
    'totalStudents': totalStudents,
    'totalTeachers': totalTeachers,
    'totalStaff': totalStaff,
    'totalAlumni': totalAlumni,
    'activeMemberships': activeMemberships,
    'inactiveMemberships': inactiveMemberships,
    'suspendedMemberships': suspendedMemberships,
    'totalCampuses': totalCampuses,
    'activeCampuses': activeCampuses,
    'annualRevenue': annualRevenue,
    'annualExpenses': annualExpenses,
    'totalFeesCollected': totalFeesCollected,
    'pendingFees': pendingFees,
    'averageAttendanceRate': averageAttendanceRate,
    'satisfactionScore': satisfactionScore,
    'feedbackCount': feedbackCount,
  };
}
