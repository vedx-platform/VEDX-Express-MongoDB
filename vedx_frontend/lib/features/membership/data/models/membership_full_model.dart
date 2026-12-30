import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/organization/data/models/organization_mini_model.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/models/emergency_contact_model.dart';
import 'package:vedx_frontend/features/user/data/models/family_model.dart';
import 'package:vedx_frontend/features/user/data/models/personal_model.dart';
import 'package:vedx_frontend/features/campus/data/models/campus_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/enums/membership_status.dart';
import 'package:vedx_frontend/features/membership/data/models/membership_mini_model.dart';
import 'package:vedx_frontend/features/membership/data/models/profile_models.dart';
import 'package:vedx_frontend/features/role/data/models/role_mini_model.dart';

class MembershipFullModel {
  final String id;
  final String userId;
  final OrganizationMiniModel? organization;
  final CampusMiniModel? campus;
  final RoleMiniModel? role;
  final MembershipStatus status;
  final String name;
  final String code;
  final String? avatarUrl;
  final Gender? gender;
  final DateTime? dob;
  final bool attendanceRequired;
  final DateTime? joinedAt;
  final DateTime? createdAt;

  final String? statusReason;
  final String? avatarId;
  final String? email;
  final String? phone;
  final int? age;
  final PersonalModel? personal;
  final FamilyModel? family;
  final EmergencyContactModel? emergency;
  final EmployeeProfileModel? employee;
  final StudentProfileModel? student;
  final DateTime? acceptedAt;
  final String? invitationNote;
  final MembershipMiniModel? invitedBy;
  final MembershipMiniModel? updatedBy;
  final DateTime? updatedAt;
  final Map<String, dynamic>? user;
  final bool fullProfile;

  const MembershipFullModel({
    required this.id,
    required this.userId,
    this.organization,
    this.campus,
    this.role,
    required this.status,
    required this.name,
    required this.code,
    this.avatarUrl,
    this.gender,
    this.dob,
    this.attendanceRequired = false,
    this.joinedAt,
    this.createdAt,
    this.statusReason,
    this.avatarId,
    this.email,
    this.phone,
    this.age,
    this.personal,
    this.family,
    this.emergency,
    this.employee,
    this.student,
    this.acceptedAt,
    this.invitationNote,
    this.invitedBy,
    this.updatedBy,
    this.updatedAt,
    this.user,
    this.fullProfile = false,
  });

  factory MembershipFullModel.fromJson(dynamic json) {
    final m = JsonUtils.toMap(json);

    return MembershipFullModel(
      id: JsonUtils.extractId(m['_id'] ?? m['id']) ?? '',
      userId: JsonUtils.extractId(m['userId']) ?? '',
      organization: m['organization'] != null
          ? OrganizationMiniModel.fromJson(m['organization'])
          : null,
      campus: m['campus'] != null
          ? CampusMiniModel.fromJson(m['campus'])
          : null,
      role: m['role'] != null ? RoleMiniModel.fromJson(m['role']) : null,
      status: MembershipStatus.fromValue(JsonUtils.getString(m, 'status')),
      statusReason: JsonUtils.getString(m, 'statusReason'),
      name: JsonUtils.getString(m, 'name') ?? '',
      code: JsonUtils.getString(m, 'code') ?? '',
      avatarId: JsonUtils.getString(m, 'avatarId'),
      avatarUrl: JsonUtils.getString(m, 'avatarUrl'),
      email: JsonUtils.getString(m, 'email'),
      phone: JsonUtils.getString(m, 'phone'),
      gender: Gender.fromValue(JsonUtils.getString(m, 'gender')),
      dob: JsonUtils.getDateTime(m, 'dob'),
      age: JsonUtils.getInt(m, 'age'),
      personal: m['personal'] != null
          ? PersonalModel.fromJson(m['personal'])
          : null,
      family: m['family'] != null ? FamilyModel.fromJson(m['family']) : null,
      emergency: m['emergency'] != null
          ? EmergencyContactModel.fromJson(m['emergency'])
          : null,
      attendanceRequired: JsonUtils.getBool(m, 'attendanceRequired'),
      employee: m['employee'] != null
          ? EmployeeProfileModel.fromJson(m['employee'])
          : null,
      student: m['student'] != null
          ? StudentProfileModel.fromJson(m['student'])
          : null,
      joinedAt: JsonUtils.getDateTime(m, 'joinedAt'),
      acceptedAt: JsonUtils.getDateTime(m, 'acceptedAt'),
      invitationNote: JsonUtils.getString(m, 'invitationNote'),
      invitedBy: m['invitedBy'] != null
          ? MembershipMiniModel.fromJson(m['invitedBy'])
          : null,
      updatedBy: m['updatedBy'] != null
          ? MembershipMiniModel.fromJson(m['updatedBy'])
          : null,
      createdAt: JsonUtils.getDateTime(m, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(m, 'updatedAt'),
      user: JsonUtils.toMap(m['user']),
      fullProfile: JsonUtils.getBool(m, 'fullProfile'),
    );
  }

  /// Converts a model instance into a map for populating initial values in the form.
  Map<String, dynamic> toFormMap() {
    return {
      'name': name,
      'status': status,
      // Student details
      'rollNumber': student?.rollNumber,
      'admissionNo': student?.admissionNo,
      'admissionDate': student?.admissionDate,

      // Employee details
      'employeeCode': code,
      'designation': employee?.designation,
      'joiningDate': employee?.joiningDate,
    };
  }
}
