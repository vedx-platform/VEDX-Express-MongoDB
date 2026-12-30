enum SortOrder { asc, desc }

extension SortOrderExt on SortOrder {
  String get value {
    switch (this) {
      case SortOrder.asc:
        return 'asc';
      case SortOrder.desc:
        return 'desc';
    }
  }

  static SortOrder fromValue(String? v) {
    if (v == 'asc') return SortOrder.asc;
    return SortOrder.desc;
  }
}
