import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';

/// Strongly typed request payload for creating a Membership.
class CreateMembershipRequest {
  final String userId;
  final String organizationId;
  final String roleId;
  final String campusId;
  final String? status;
  final Map<String, dynamic>? studentDetails;
  final Map<String, dynamic>? employeeDetails;

  const CreateMembershipRequest({
    required this.userId,
    required this.organizationId,
    required this.roleId,
    required this.campusId,
    this.status,
    this.studentDetails,
    this.employeeDetails,
  });

  /// Safely constructs a [CreateMembershipRequest] from raw form values map.
  factory CreateMembershipRequest.fromForm(Map<String, dynamic> form) {
    final userId = form['userId']?.toString() ?? '';

    final orgVal = form['organization'];
    final organizationId = (() {
      if (orgVal is OrganizationMiniModel) return orgVal.id;
      if (orgVal is String) return orgVal;
      return form['organizationId']?.toString() ?? '';
    })();

    final roleVal = form['role'];
    final roleId = (() {
      if (roleVal is String) return roleVal;
      if (roleVal != null && roleVal is Map) return roleVal['id']?.toString() ?? '';
      return form['roleId']?.toString() ?? '';
    })();

    final campusVal = form['campus'];
    final campusId = (() {
      if (campusVal is String) return campusVal;
      if (campusVal != null && campusVal is Map) return campusVal['id']?.toString() ?? '';
      return form['campusId']?.toString() ?? '';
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

    return CreateMembershipRequest(
      userId: userId,
      organizationId: organizationId,
      roleId: roleId,
      campusId: campusId,
      status: form['status']?.toString(),
      studentDetails: studentMap.isNotEmpty ? studentMap : null,
      employeeDetails: employeeMap.isNotEmpty ? employeeMap : null,
    );
  }

  /// Pre-flight domain validation logic. Returns error message if invalid, null if valid.
  String? validate() {
    if (userId.trim().isEmpty) return 'User is required.';
    if (organizationId.trim().isEmpty) return 'Organization is required.';
    if (campusId.trim().isEmpty) return 'Campus is required.';
    if (roleId.trim().isEmpty) return 'Role is required.';
    return null;
  }

  /// Serializes request to clean JSON for API POST request.
  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'userId': userId.trim(),
      'organizationId': organizationId.trim(),
      'campusId': campusId.trim(),
      'roleId': roleId.trim(),
    };
    if (status != null && status!.isNotEmpty) {
      data['status'] = status;
    }
    if (studentDetails != null && studentDetails!.isNotEmpty) {
      data['student'] = studentDetails;
    }
    if (employeeDetails != null && employeeDetails!.isNotEmpty) {
      data['employee'] = employeeDetails;
    }

    return data;
  }
}
