import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for updating an existing Membership (partial patch).
class UpdateMembershipRequest {
  final String? roleId;
  final String? campusId;
  final String? status;
  final Map<String, dynamic>? studentDetails;
  final Map<String, dynamic>? employeeDetails;

  const UpdateMembershipRequest({
    this.roleId,
    this.campusId,
    this.status,
    this.studentDetails,
    this.employeeDetails,
  });

  /// Safely constructs an [UpdateMembershipRequest] from raw form values map.
  factory UpdateMembershipRequest.fromForm(Map<String, dynamic> form) {
    final roleVal = form['role'];
    final roleId = (() {
      if (roleVal is String) return roleVal;
      if (roleVal != null && roleVal is Map) return roleVal['id']?.toString();
      return form['roleId']?.toString();
    })();

    final campusVal = form['campus'];
    final campusId = (() {
      if (campusVal is String) return campusVal;
      if (campusVal != null && campusVal is Map) return campusVal['id']?.toString();
      return form['campusId']?.toString();
    })();

    final studentMap = {
      'rollNumber': form['rollNumber'],
      'admissionNo': form['admissionNo'],
      'admissionDate': form['admissionDate'],
    }..removeWhere((_, v) => v == null);

    final employeeMap = {
      'employeeCode': form['employeeCode'],
      'designation': form['designation'],
      'joiningDate': form['joiningDate'],
    }..removeWhere((_, v) => v == null);

    return UpdateMembershipRequest(
      roleId: roleId,
      campusId: campusId,
      status: form['status']?.toString(),
      studentDetails: studentMap.isNotEmpty ? studentMap : null,
      employeeDetails: employeeMap.isNotEmpty ? employeeMap : null,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (roleId != null && roleId!.trim().isEmpty) {
      return 'Role ID cannot be empty.';
    }
    return null;
  }

  /// Serializes request to clean JSON for API PATCH request.
  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({
      'roleId': roleId?.trim(),
      'campusId': campusId?.trim(),
      'status': status,
      'student': studentDetails,
      'employee': employeeDetails,
    });
  }
}
