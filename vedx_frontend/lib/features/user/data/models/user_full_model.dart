import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';

import 'package:vedx_frontend/features/user/data/models/personal_model.dart';
import 'package:vedx_frontend/features/user/data/models/family_model.dart';
import 'package:vedx_frontend/features/user/data/models/address_model.dart';
import 'package:vedx_frontend/features/user/data/models/emergency_contact_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_mini_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';

class UserFullModel {
  final String id;
  final String name;
  final String username;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String? avatarId;
  final String bio;
  final Gender? gender;
  final DateTime? dob;
  final int? age;
  final bool isVerified;
  final bool isAdmin;
  final UserStatus status;
  final String? statusReason;
  final DateTime? suspendedUntil;
  final bool isPrivate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? deletedReason;
  final bool fullProfile;

  final String? aadhaar;
  final List<UserEducationModel>? education;
  final List<String>? skills;

  final PersonalModel? personal;
  final FamilyModel? family;
  final EmergencyContactModel? emergency;
  final UserAddressesModel? address;

  final UserMiniModel? createdBy;
  final UserMiniModel? updatedBy;

  const UserFullModel({
    required this.id,
    required this.name,
    required this.username,
    this.email,
    this.phone,
    this.avatarUrl,
    this.avatarId,
    required this.bio,
    this.gender,
    this.dob,
    this.age,
    required this.isVerified,
    this.isAdmin = false,
    required this.status,
    this.statusReason,
    this.suspendedUntil,
    required this.isPrivate,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.deletedReason,
    this.aadhaar,
    this.education,
    this.skills,
    this.personal,
    this.family,
    this.emergency,
    this.address,
    this.createdBy,
    this.updatedBy,
    this.fullProfile = false,
  });

  factory UserFullModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return UserFullModel(
      id: JsonUtils.getString(map, 'id') ?? '',
      name: JsonUtils.getString(map, 'name') ?? '',
      username: JsonUtils.getString(map, 'username') ?? '',
      email: JsonUtils.getString(map, 'email'),
      phone: JsonUtils.getString(map, 'phone'),
      avatarUrl: JsonUtils.getString(map, 'avatarUrl'),
      avatarId: JsonUtils.getString(map, 'avatarId'),
      bio: JsonUtils.getString(map, 'bio') ?? '',
      gender: Gender.fromValue(JsonUtils.getString(map, 'gender')),
      dob: JsonUtils.getDateTime(map, 'dob'),
      age: JsonUtils.getInt(map, 'age'),
      isVerified: JsonUtils.getBool(map, 'isVerified'),
      isAdmin: JsonUtils.getBool(map, 'isAdmin'),
      status: UserStatus.fromValue(JsonUtils.getString(map, 'status')),
      statusReason: JsonUtils.getString(map, 'statusReason'),
      suspendedUntil: JsonUtils.getDateTime(map, 'suspendedUntil'),
      isPrivate: JsonUtils.getBool(map, 'isPrivate'),
      createdAt: JsonUtils.getDateTime(map, 'createdAt'),
      updatedAt: JsonUtils.getDateTime(map, 'updatedAt'),
      deletedAt: JsonUtils.getDateTime(map, 'deletedAt'),
      deletedReason: JsonUtils.getString(map, 'deletedReason'),
      aadhaar: JsonUtils.getString(map, 'aadhaar'),
      education: map['education'] != null
          ? (map['education'] as List)
                .map((e) => UserEducationModel.fromJson(e))
                .toList()
          : null,
      skills: map['skills'] != null
          ? (map['skills'] as List).map((e) => e.toString()).toList()
          : null,
      personal: map['personal'] != null
          ? PersonalModel.fromJson(map['personal'])
          : null,
      family: map['family'] != null
          ? FamilyModel.fromJson(map['family'])
          : null,
      emergency: map['emergency'] != null
          ? EmergencyContactModel.fromJson(map['emergency'])
          : null,
      address: map['address'] != null
          ? UserAddressesModel.fromJson(map['address'])
          : null,
      createdBy: map['createdBy'] != null
          ? UserMiniModel.fromJson(map['createdBy'])
          : null,
      updatedBy: map['updatedBy'] != null
          ? UserMiniModel.fromJson(map['updatedBy'])
          : null,
      fullProfile: JsonUtils.getBool(map, 'fullProfile'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      if (email != null) 'email': email,
      if (phone != null) 'phone': phone,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (avatarId != null) 'avatarId': avatarId,
      'bio': bio,
      if (gender != null) 'gender': gender!.value,
      if (dob != null) 'dob': dob!.toIso8601String(),
      if (age != null) 'age': age,
      'isVerified': isVerified,
      'status': status.value,
      if (statusReason != null) 'statusReason': statusReason,
      if (suspendedUntil != null)
        'suspendedUntil': suspendedUntil!.toIso8601String(),
      'isPrivate': isPrivate,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (deletedAt != null) 'deletedAt': deletedAt!.toIso8601String(),
      if (deletedReason != null) 'deletedReason': deletedReason,
      if (aadhaar != null) 'aadhaar': aadhaar,
      if (education != null)
        'education': education!.map((e) => e.toJson()).toList(),
      if (skills != null) 'skills': skills,
      if (personal != null) 'personal': personal!.toJson(),
      if (family != null) 'family': family!.toJson(),
      if (emergency != null) 'emergency': emergency!.toJson(),
      if (address != null) 'address': address!.toJson(),
      if (createdBy != null) 'createdBy': createdBy,
      if (updatedBy != null) 'updatedBy': updatedBy,
    };
  }
}
