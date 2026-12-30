import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/shared/utils/json_utils.dart';

class PaginatedResponse<T> {
  final List<T> items;
  final String? nextCursor;
  final bool hasMore;

  const PaginatedResponse({
    required this.items,
    required this.nextCursor,
    required this.hasMore,
  });

  /* ================= API FACTORIES ================= */

  factory PaginatedResponse.fromApi(
    dynamic payload,
    T Function(dynamic json) fromJson,
  ) {
    final map = JsonUtils.toMap(payload);

    return PaginatedResponse<T>(
      items: JsonUtils.parseList(map['data'], fromJson),
      nextCursor: map['nextCursor']?.toString(),
      hasMore: map['hasMore'] ?? false,
    );
  }
}

typedef PaginatedFetcher<T> =
    Future<PaginatedResponse<T>> Function({
      String? cursor,
      String? search,
      Map<String, dynamic>? filters,
      SortOrder? sortOrder,
    });
