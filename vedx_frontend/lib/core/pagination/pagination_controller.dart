import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/shared/components/dropdown.dart';
import 'package:vedx_frontend/core/api/network_exception.dart';

class PaginationController<T> {
  PaginationController({required this.fetch}) {
    ever(search, (_) => _onQueryChanged());
    ever(filters, (_) => _onQueryChanged());
    ever(sortOrder, (_) => _onQueryChanged());

    loadInitial();
  }

  /* ================= CONFIG ================= */

  static const _debounceDuration = Duration(milliseconds: 800);

  final PaginatedFetcher<T> fetch;

  /* ================= STATE ================= */

  final RxList<T> items = <T>[].obs;
  final RxBool loading = false.obs;
  final RxBool hasMore = true.obs;
  final RxString error = ''.obs;
  final RxInt errorStatusCode = 0.obs;

  final TextEditingController textController = TextEditingController();

  /* ================= QUERY ================= */

  final RxString search = ''.obs;
  final RxMap<String, dynamic> filters = <String, dynamic>{}.obs;
  final Rx<SortOrder> sortOrder = SortOrder.desc.obs;

  String? _cursor;
  bool _fetching = false;
  bool _queryChanging = false;
  Timer? _debounce;
  int _requestId = 0;
  int _lastLoadTime = 0;

  /* ================= UI HELPERS ================= */

  bool get isLoading => loading.value;
  bool get isInitialLoading => isLoading && items.isEmpty;
  bool get isLoadingMore => isLoading && items.isNotEmpty;
  bool get hasError => error.isNotEmpty;

  /* ================= PUBLIC ================= */

  Future<void> loadInitial() async {
    if (loading.value) return;

    _cursor = null;
    hasMore.value = true;
    items.clear();
    errorStatusCode.value = 0;

    await _load();
  }

  Future<void> loadMore() async {
    if (loading.value || !hasMore.value || _queryChanging) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastLoadTime < 500) return;
    _lastLoadTime = now;

    await _load();
  }

  /* ================= QUERY SETTERS ================= */

  void setSearch(String value) {
    final trimmed = value.trim();
    if (search.value == trimmed) return;
    search.value = trimmed;
  }

  void setFilter(String key, dynamic value) {
    if (filters[key] == value) return;
    filters[key] = value;
  }

  void removeFilter(String key) => filters.remove(key);

  void clearFilters() => filters.clear();

  void setSortOrder(SortOrder order) => sortOrder.value = order;

  /* ================= INTERNAL ================= */

  void _onQueryChanged() {
    _queryChanging = true;
    _debounce?.cancel();

    _debounce = Timer(_debounceDuration, () async {
      _queryChanging = false;
      await loadInitial();
    });
  }

  Future<void> _load() async {
    if (_fetching) return;
    if (!hasMore.value && items.isNotEmpty) return;

    final currentRequestId = ++_requestId;
    _fetching = true;
    loading.value = true;
    error.value = '';

    try {
      final res = await fetch(
        cursor: _cursor,
        search: search.value.isEmpty ? null : search.value,
        filters: filters.isEmpty ? null : Map<String, dynamic>.from(filters),
        sortOrder: sortOrder.value,
      );

      if (currentRequestId != _requestId) return;

      items.addAll(res.items);
      _cursor = res.nextCursor;
      hasMore.value = res.hasMore;
    } catch (e) {
      if (currentRequestId != _requestId) return;
      error.value = e.toString();
      if (e is NetworkException) {
        errorStatusCode.value = e.statusCode ?? 500;
      } else {
        errorStatusCode.value = 500;
      }
    } finally {
      if (currentRequestId == _requestId) {
        loading.value = false;
        _fetching = false;
      }
    }
  }

  void removeById(String id) {
    items.removeWhere((item) {
      try {
        final itemId = (item as dynamic).id;
        return itemId?.toString() == id;
      } catch (_) {
        return false;
      }
    });
  }

  void dispose() {
    _debounce?.cancel();
    textController.dispose();
  }
}
