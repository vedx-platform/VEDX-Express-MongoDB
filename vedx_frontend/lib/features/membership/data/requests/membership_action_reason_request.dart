import 'package:vedx_frontend/shared/utils/json_utils.dart';

/// Strongly typed request payload for membership status transition actions (reject, suspend, revoke).
class MembershipActionReasonRequest {
  final String? reason;

  const MembershipActionReasonRequest({this.reason});

  Map<String, dynamic> toJson() {
    return JsonUtils.removeNulls({'reason': reason?.trim()});
  }
}
