class JsonUtils {
  /* =========================================================
     MAP HELPERS
  ========================================================= */

  /// Remove Mongo _id safely
  static Map<String, dynamic> removeId(Map<String, dynamic> data) {
    final cleaned = Map<String, dynamic>.from(data);
    cleaned.remove('_id');
    return cleaned;
  }

  /// Convert dynamic JSON to Map< String, dynamic >
  static Map<String, dynamic> toMap(dynamic raw) {
    if (raw == null) return <String, dynamic>{};

    if (raw is Map<String, dynamic>) {
      return raw;
    }

    if (raw is Map) {
      return raw.map(
        (key, value) => MapEntry(key.toString(), _normalize(value)),
      );
    }

    throw ArgumentError("Invalid map source: $raw");
  }

  /// Merge two maps safely (second overrides first)
  static Map<String, dynamic> merge(
    Map<String, dynamic> base,
    Map<String, dynamic> override,
  ) {
    return {...base, ...override};
  }

  /* =========================================================
     LIST HELPERS
  ========================================================= */

  /// Safe list parsing with normalization
  static List<T> parseList<T>(
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw is! List) return <T>[];

    return raw
        .whereType<Map>() // 🔥 CRITICAL
        .map<T>((item) => fromJson(toMap(item)))
        .toList();
  }

  /// Convert list of models to JSON list
  static List<Map<String, dynamic>> toJsonList(
    List<dynamic>? list,
    Map<String, dynamic> Function(dynamic) toJson,
  ) {
    if (list == null) return [];
    return list.map((e) => toJson(e)).toList();
  }

  /// Parse list of primitives (String, int, etc.)
  static List<T> toList<T>(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null || v is! List) return <T>[];
    return v.map((e) => e as T).toList();
  }

  static List<String> toStringList(dynamic raw) {
    if (raw == null || raw is! List) return [];
    return raw.map((e) => e.toString()).toList();
  }

  /* =========================================================
     SAFE READERS
  ========================================================= */

  static String? getString(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    return v.toString();
  }

  static int? getInt(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v is int) return v;
    if (v is String) return int.tryParse(v);
    return null;
  }

  static double? getDouble(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v is double) return v;
    if (v is int) return v.toDouble();
    if (v is String) return double.tryParse(v);
    return null;
  }

  static bool getBool(
    Map<String, dynamic> json,
    String key, {
    bool defaultValue = false,
  }) {
    final v = json[key];
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == "true";
    if (v is int) return v == 1;
    return defaultValue;
  }

  static DateTime? getDateTime(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    return DateTime.tryParse(v.toString());
  }

  static List<String>? getStringList(Map<String, dynamic> json, String key) {
    final v = json[key];
    if (v == null) return null;
    if (v is List) {
      return v.map((e) => e.toString()).toList();
    }
    return null;
  }

  /* =========================================================
     OBJECT ID HELPERS (MONGODB)
  ========================================================= */

  /// Extract _id from populated or raw value
  static String? extractId(dynamic value) {
    if (value == null) return null;
    if (value is Map) return value["_id"]?.toString();
    return value.toString();
  }

  static String? extractName(dynamic value) {
    if (value == null) return null;
    if (value is Map) return value["name"]?.toString();
    return value.toString();
  }

  /// Extract populated field safely
  static T? extract<T>(dynamic value, String key) {
    if (value is Map) {
      return value[key] as T?;
    }
    return null;
  }

  /// Extract list of primitives safely
  static List<T>? extractList<T>(dynamic value, String key) {
    if (value is Map) {
      final v = value[key];
      if (v is List) {
        return v.whereType<T>().toList();
      }
    }
    return null;
  }

  /* =========================================================
     FORM / NESTED MAP HELPERS
  ========================================================= */

  /// Resolves a dot-notated key from a flat or nested map.
  /// e.g. resolveNested({'address.city': 'Delhi'}, 'address.city') → 'Delhi'
  /// e.g. resolveNested({'address': {'city': 'Delhi'}}, 'address.city') → 'Delhi'
  static dynamic resolveNested(Map<String, dynamic> map, String key) {
    if (map.containsKey(key)) return map[key];
    final parts = key.split('.');
    if (parts.length == 1) return null;
    dynamic current = map;
    for (final part in parts) {
      if (current is! Map || !current.containsKey(part)) return null;
      current = current[part];
    }
    return current;
  }

  /* =========================================================
     CLEANUP HELPERS
  ========================================================= */

  /// Remove null values from map recursively
  static Map<String, dynamic> removeNulls(Map<String, dynamic> map) {
    final cleaned = <String, dynamic>{};
    map.forEach((key, value) {
      if (value == null) return;

      if (value is Map<String, dynamic>) {
        final inner = removeNulls(value);
        if (inner.isNotEmpty) cleaned[key] = inner;
      } else if (value is Map) {
        final inner = removeNulls(toMap(value));
        if (inner.isNotEmpty) cleaned[key] = inner;
      } else if (value is List) {
        cleaned[key] = value.map((e) {
          if (e is Map<String, dynamic>) return removeNulls(e);
          if (e is Map) return removeNulls(toMap(e));
          return e;
        }).toList();
      } else {
        cleaned[key] = value;
      }
    });
    return cleaned;
  }

  /// Remove empty strings
  static Map<String, dynamic> removeEmptyStrings(Map<String, dynamic> map) {
    final cleaned = <String, dynamic>{};
    map.forEach((key, value) {
      if (value is String && value.trim().isEmpty) return;
      cleaned[key] = value;
    });
    return cleaned;
  }

  /* =========================================================
     INTERNAL NORMALIZER
  ========================================================= */

  /// Recursive normalizer (handles nested objects & arrays)
  static dynamic _normalize(dynamic value) {
    if (value is Map) {
      return toMap(value);
    }
    if (value is List) {
      return value.map(_normalize).toList();
    }
    return value;
  }
}
