import 'package:vedx_frontend/shared/utils/json_utils.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';

import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';

class UserPublicModel {
  final String id;
  final String name;
  final String username;
  final String? avatarUrl;
  final String bio;
  final Gender? gender;
  final bool isVerified;
  final UserStatus status;
  final bool isPrivate;
  final DateTime? createdAt;
  final List<UserEducationModel>? education;
  final List<String>? skills;

  const UserPublicModel({
    required this.id,
    required this.name,
    required this.username,
    this.avatarUrl,
    required this.bio,
    this.gender,
    required this.isVerified,
    required this.status,
    required this.isPrivate,
    this.createdAt,
    this.education,
    this.skills,
  });

  factory UserPublicModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return UserPublicModel(
      id: JsonUtils.getString(map, 'id') ?? '',
      name: JsonUtils.getString(map, 'name') ?? '',
      username: JsonUtils.getString(map, 'username') ?? '',
      avatarUrl: JsonUtils.getString(map, 'avatarUrl'),
      bio: JsonUtils.getString(map, 'bio') ?? '',
      gender: Gender.fromValue(JsonUtils.getString(map, 'gender')),
      isVerified: JsonUtils.getBool(map, 'isVerified'),
      status: UserStatus.fromValue(JsonUtils.getString(map, 'status')),
      isPrivate: JsonUtils.getBool(map, 'isPrivate'),
      createdAt: JsonUtils.getDateTime(map, 'createdAt'),
      education: map['education'] != null
          ? (map['education'] as List)
                .map((e) => UserEducationModel.fromJson(e))
                .toList()
          : null,
      skills: map['skills'] != null
          ? (map['skills'] as List).map((e) => e.toString()).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      'bio': bio,
      if (gender != null) 'gender': gender!.value,
      'isVerified': isVerified,
      'status': status.value,
      'isPrivate': isPrivate,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (education != null)
        'education': education!.map((e) => e.toJson()).toList(),
      if (skills != null) 'skills': skills,
    };
  }
}
