import 'package:vedx_frontend/shared/utils/json_utils.dart';

class SocialModel {
  final int followersCount;
  final int followingCount;
  final int postsCount;

  const SocialModel({
    required this.followersCount,
    required this.followingCount,
    required this.postsCount,
  });

  factory SocialModel.fromJson(dynamic json) {
    final map = JsonUtils.toMap(json);
    return SocialModel(
      followersCount: JsonUtils.getInt(map, 'followersCount') ?? 0,
      followingCount: JsonUtils.getInt(map, 'followingCount') ?? 0,
      postsCount: JsonUtils.getInt(map, 'postsCount') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'followersCount': followersCount,
      'followingCount': followingCount,
      'postsCount': postsCount,
    };
  }
}
