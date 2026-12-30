import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Employee profile data model for membership details
class EmployeeProfileModel {
  final String? designation;
  final DateTime? joiningDate;
  final String? type;
  final num? experience;
  final String? vehicleLicenseNumber;

  const EmployeeProfileModel({
    this.designation,
    this.joiningDate,
    this.type,
    this.experience,
    this.vehicleLicenseNumber,
  });

  factory EmployeeProfileModel.fromJson(dynamic json) {
    if (json == null) {
      return const EmployeeProfileModel();
    }
    final m = JsonUtils.toMap(json);
    return EmployeeProfileModel(
      designation: JsonUtils.getString(m, 'designation'),
      joiningDate: JsonUtils.getDateTime(m, 'joiningDate'),
      type: JsonUtils.getString(m, 'type'),
      experience: JsonUtils.getDouble(m, 'experience'),
      vehicleLicenseNumber: JsonUtils.getString(m, 'vehicleLicenseNumber'),
    );
  }

  factory EmployeeProfileModel.mock() {
    return EmployeeProfileModel(
      designation: "Teacher",
      joiningDate: DateTime.now(),
      type: "FULL_TIME",
    );
  }
}

/// Student profile data model for membership details
class StudentProfileModel {
  final AcademicUnitRef? academicUnit;
  final String? rollNumber;
  final String? admissionNo;
  final DateTime? admissionDate;

  const StudentProfileModel({
    this.academicUnit,
    this.rollNumber,
    this.admissionNo,
    this.admissionDate,
  });

  factory StudentProfileModel.fromJson(dynamic json) {
    if (json == null) {
      return const StudentProfileModel();
    }
    final m = JsonUtils.toMap(json);
    return StudentProfileModel(
      academicUnit: m['academicUnitId'] != null || m['academicUnit'] != null
          ? AcademicUnitRef.fromJson(m['academicUnitId'] ?? m['academicUnit'])
          : null,
      rollNumber: JsonUtils.getString(m, 'rollNumber'),
      admissionNo: JsonUtils.getString(m, 'admissionNo'),
      admissionDate: JsonUtils.getDateTime(m, 'admissionDate'),
    );
  }

  factory StudentProfileModel.mock() {
    return StudentProfileModel(
      rollNumber: "2024001",
      admissionNo: "ADM2024001",
      admissionDate: DateTime.now(),
    );
  }
}

/// Academic unit reference (batch, section, etc.)
class AcademicUnitRef {
  final String id;
  final String name;
  final String? type;

  const AcademicUnitRef({required this.id, required this.name, this.type});

  factory AcademicUnitRef.fromJson(dynamic json) {
    if (json is String) {
      return AcademicUnitRef(id: json, name: 'Unknown');
    }
    final m = JsonUtils.toMap(json);
    return AcademicUnitRef(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      name: JsonUtils.getString(m, 'name') ?? '',
      type: JsonUtils.getString(m, 'type'),
    );
  }
}
