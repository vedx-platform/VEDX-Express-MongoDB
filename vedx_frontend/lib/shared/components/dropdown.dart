import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/durations.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/core/pagination/paginated_response.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/filter_chip.dart';
import 'package:vedx_frontend/shared/components/input_field.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';

export 'package:vedx_frontend/core/pagination/paginated_response.dart'
    show PaginatedFetcher;

class AppDropdown<T> extends StatefulWidget {
  final String label;
  final List<T>? items;
  final String Function(T) labelBuilder;
  final String? Function(T)? descriptionBuilder;
  final dynamic Function(T)? leadingBuilder;
  final Widget? Function(T)? trailingBuilder;
  final Color? Function(T)? colorBuilder;
  final bool isMultiSelect;
  final bool isFilterChip;
  final bool isRequired;
  final String? errorText;
  final List<T> disabledItems;
  final String? hintText;
  final dynamic initialValue;
  final ValueChanged<dynamic>? onChanged;
  final Future<List<T>> Function(String)? onSearch;
  final PaginatedFetcher<T>? paginatedFetcher;
  final Map<String, dynamic>? filters;
  final bool enabled;
  final Widget Function(
    BuildContext context,
    T item,
    bool isSelected,
    VoidCallback onTap,
  )?
  itemBuilder;
  final Widget Function(
    BuildContext context,
    Set<T> selected,
    String? errorText,
    VoidCallback openBottomSheet,
  )?
  customTriggerBuilder;

  final Widget? prefixIcon;
  final Widget? suffixIcon;

  final FormFieldValidator<dynamic>? validator;
  final FormFieldSetter<dynamic>? onSaved;
  final AutovalidateMode autoValidateMode;
  final FocusNode? focusNode;
  final bool hasBottomMargin;

  /// When [false], removes the background fill from the input, overriding
  /// the global theme. The border and all other styles are preserved.
  final bool isFilled;

  const AppDropdown({
    super.key,
    required this.label,
    this.items,
    required this.labelBuilder,
    this.descriptionBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
    this.colorBuilder,
    this.isMultiSelect = false,
    this.isFilterChip = false,
    this.disabledItems = const [],
    this.hintText,
    this.initialValue,
    this.onChanged,
    this.onSearch,
    this.paginatedFetcher,
    this.filters,
    this.isRequired = false,
    this.errorText,
    this.enabled = true,
    this.itemBuilder,
    this.customTriggerBuilder,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onSaved,
    this.autoValidateMode = AutovalidateMode.onUserInteraction,
    this.focusNode,
    this.hasBottomMargin = true,
    this.isFilled = false,
  }) : assert(
         items != null || paginatedFetcher != null,
         'Either items or paginatedFetcher must be provided',
       );

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  late Set<T> _selected;
  List<T> _items = [];

  String? _cursor;
  bool _hasMore = false;
  final GlobalKey<FormFieldState<Set<T>>> _formFieldKey =
      GlobalKey<FormFieldState<Set<T>>>();
  FocusNode? _internalFocusNode;
  FocusNode get _effectiveFocusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _items = List<T>.from(widget.items ?? []);
    _syncFromInitial();
  }

  @override
  void dispose() {
    _internalFocusNode?.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant AppDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.focusNode != oldWidget.focusNode) {
      if (widget.focusNode != null) {
        _internalFocusNode?.dispose();
        _internalFocusNode = null;
      }
    }

    if (widget.items != null && widget.items != oldWidget.items) {
      _items = List<T>.from(widget.items!);
    }

    if (widget.initialValue != oldWidget.initialValue ||
        (_selected.isEmpty && widget.initialValue != null)) {
      _syncFromInitial();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _formFieldKey.currentState?.didChange(_selected);
      });
    }

    if (widget.paginatedFetcher != oldWidget.paginatedFetcher) {
      // Reset paginated state; data will be fetched when the user opens the sheet.
      _items = List<T>.from(widget.items ?? []);
      _cursor = null;
      _hasMore = false;
    }
  }

  void _syncFromInitial() {
    if (widget.isMultiSelect) {
      if (widget.initialValue is Iterable) {
        _selected = Set<T>.from(
          (widget.initialValue as Iterable).whereType<T>(),
        );
      } else if (widget.initialValue is T) {
        _selected = {widget.initialValue as T};
      } else {
        _selected = <T>{};
      }
    } else {
      if (widget.initialValue is T) {
        _selected = {widget.initialValue as T};
      } else if (widget.initialValue is Iterable &&
          (widget.initialValue as Iterable).isNotEmpty) {
        final first = (widget.initialValue as Iterable).first;
        if (first is T) {
          _selected = {first};
        } else {
          _selected = <T>{};
        }
      } else {
        _selected = <T>{};
      }
    }
  }

  void _emit() {
    if (!widget.enabled) return;

    final currentSelected = _selected;
    widget.onChanged?.call(
      widget.isMultiSelect
          ? currentSelected.toList()
          : currentSelected.isEmpty
          ? null
          : currentSelected.first,
    );
  }

  void _openBottomSheet() {
    if (!widget.enabled) return;

    final currentSelected = _selected;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      showDragHandle: false,
      builder: (context) {
        return _DropdownBottomSheet<T>(
          label: widget.label,
          hint: widget.hintText,
          initialItems: _items,
          initialSelected: currentSelected,
          initialCursor: _cursor,
          initialHasMore: _hasMore,
          initialError: null,
          disabledItems: widget.disabledItems,
          labelBuilder: widget.labelBuilder,
          descriptionBuilder: widget.descriptionBuilder,
          leadingBuilder: widget.leadingBuilder,
          trailingBuilder: widget.trailingBuilder,
          colorBuilder: widget.colorBuilder,
          isMultiSelect: widget.isMultiSelect,
          onSearch: widget.onSearch,
          paginatedFetcher: widget.paginatedFetcher,
          filters: widget.filters,
          itemBuilder: widget.itemBuilder,
          onConfirmed: (selected, items, cursor, hasMore, isSearchEmpty) {
            setState(() {
              _selected = selected;
              if (widget.paginatedFetcher != null && isSearchEmpty) {
                _items = items;
              }
              _cursor = cursor;
              _hasMore = hasMore;
            });
            _formFieldKey.currentState?.didChange(selected);
            _emit();
          },
        );
      },
    );
  }

  String get _displayHint {
    if (widget.isFilterChip) {
      return widget.hintText ?? widget.label;
    }
    return widget.hintText ?? "Select ${widget.label}";
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.enabled,
      child: FormField<Set<T>>(
        key: _formFieldKey,
        initialValue: _selected,
        autovalidateMode: widget.autoValidateMode,
        onSaved: (val) {
          final dynamic output = widget.isMultiSelect
              ? (val?.toList() ?? [])
              : (val?.isNotEmpty == true ? val!.first : null);
          widget.onSaved?.call(output);
        },
        validator: (val) {
          final dynamic output = widget.isMultiSelect
              ? (val?.toList() ?? [])
              : (val?.isNotEmpty == true ? val!.first : null);
          return widget.validator?.call(output);
        },
        builder: (state) {
          if (widget.customTriggerBuilder != null) {
            return widget.customTriggerBuilder!(
              context,
              _selected,
              state.errorText,
              _openBottomSheet,
            );
          }
          return widget.isFilterChip
              ? _buildFilter(errorText: widget.errorText ?? state.errorText)
              : _buildStandard(errorText: widget.errorText ?? state.errorText);
        },
      ),
    );
  }

  Widget? _buildPrefixWidget() {
    if (widget.prefixIcon == null) return null;
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.md, right: AppSpacing.xs),
      child: IconTheme(
        data: IconThemeData(
          color: widget.enabled
              ? AppColors.onSurfaceVariant(context)
              : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          size: 20.0,
        ),
        child: widget.prefixIcon!,
      ),
    );
  }

  Widget _buildSuffixWidget() {
    final iconWidget =
        widget.suffixIcon ??
        (!widget.enabled
            ? const Icon(Icons.lock_outline_rounded)
            : const Icon(Icons.arrow_drop_down));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: IconTheme(
        data: IconThemeData(
          color: widget.enabled
              ? AppColors.onSurfaceVariant(context)
              : AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
          size: 20.0,
        ),
        child: iconWidget,
      ),
    );
  }

  Widget _buildStandard({String? errorText}) {
    final currentSelected = _selected;
    final showHint = currentSelected.isEmpty;

    return AppInputField(
      label: widget.label,
      isRequired: widget.isRequired,
      enabled: widget.enabled,
      hasBottomMargin: widget.hasBottomMargin,
      child: Focus(
        focusNode: _effectiveFocusNode,
        canRequestFocus: widget.enabled,
        onKeyEvent: (node, event) {
          if (widget.enabled &&
              event is KeyDownEvent &&
              (event.logicalKey == LogicalKeyboardKey.enter ||
                  event.logicalKey == LogicalKeyboardKey.space)) {
            _openBottomSheet();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: InkWell(
          onTap: widget.enabled ? _openBottomSheet : null,
          borderRadius: AppRadius.md,
          child: AnimatedBuilder(
            animation: _effectiveFocusNode,
            builder: (context, child) => InputDecorator(
              isFocused: _effectiveFocusNode.hasFocus,
              isEmpty: showHint,
              decoration: InputDecoration(
                hintText: _displayHint,
                hintMaxLines: 1,
                errorText: errorText,
                enabled: widget.enabled,
                prefixIcon: _buildPrefixWidget(),
                suffixIcon: _buildSuffixWidget(),
                // Override global filled:true theme when isFilled is false
                filled: widget.isFilled,
                fillColor: widget.isFilled ? null : Colors.transparent,
              ),
              child: child,
            ),
            child: widget.isMultiSelect
                ? (showHint
                      ? const Text(
                          ' ',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, height: 1.2),
                        )
                      : Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: currentSelected
                              .map(
                                (e) => AppChip(
                                  variant: AppChipVariant.outline,
                                  label: widget.labelBuilder(e),
                                  showClose:
                                      widget.isMultiSelect && widget.enabled,
                                  onClose: widget.enabled
                                      ? () {
                                          if (mounted) {
                                            setState(() {
                                              _selected.remove(e);
                                            });
                                            _formFieldKey.currentState
                                                ?.didChange(_selected);
                                            _emit();
                                          }
                                        }
                                      : null,
                                ),
                              )
                              .toList(),
                        ))
                : Text(
                    currentSelected.isEmpty
                        ? ' '
                        : widget.labelBuilder(currentSelected.first),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: widget.enabled
                          ? AppColors.onSurface(context)
                          : AppColors.onSurface(
                              context,
                            ).withValues(alpha: 0.75),
                      height: 1.2,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilter({String? errorText}) {
    final currentSelected = _selected;
    final text = currentSelected.isEmpty
        ? _displayHint
        : currentSelected.length == 1
        ? widget.labelBuilder(currentSelected.first)
        : "${currentSelected.length} selected";

    return Focus(
      focusNode: _effectiveFocusNode,
      canRequestFocus: widget.enabled,
      onKeyEvent: (node, event) {
        if (widget.enabled &&
            event is KeyDownEvent &&
            (event.logicalKey == LogicalKeyboardKey.enter ||
                event.logicalKey == LogicalKeyboardKey.space)) {
          _openBottomSheet();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: AppFilterChip(
        label: text,
        hasValue: currentSelected.isNotEmpty,
        enabled: widget.enabled,
        errorText: errorText,
        onTap: _openBottomSheet,
      ),
    );
  }
}

class _DropdownBottomSheet<T> extends StatefulWidget {
  final String label;
  final String? hint;
  final List<T> initialItems;
  final Set<T> initialSelected;
  final List<T> disabledItems;
  final String Function(T) labelBuilder;
  final String? Function(T)? descriptionBuilder;
  final dynamic Function(T)? leadingBuilder;
  final Widget? Function(T)? trailingBuilder;
  final Color? Function(T)? colorBuilder;
  final bool isMultiSelect;
  final Future<List<T>> Function(String)? onSearch;
  final PaginatedFetcher<T>? paginatedFetcher;
  final Map<String, dynamic>? filters;
  final Widget Function(
    BuildContext context,
    T item,
    bool isSelected,
    VoidCallback onTap,
  )?
  itemBuilder;
  final String? initialCursor;
  final bool initialHasMore;
  final String? initialError;
  final void Function(
    Set<T> selected,
    List<T> items,
    String? cursor,
    bool hasMore,
    bool isSearchEmpty,
  )
  onConfirmed;

  const _DropdownBottomSheet({
    required this.label,
    this.hint,
    required this.initialItems,
    required this.initialSelected,
    required this.disabledItems,
    required this.labelBuilder,
    this.descriptionBuilder,
    this.leadingBuilder,
    this.trailingBuilder,
    this.colorBuilder,
    required this.isMultiSelect,
    this.onSearch,
    this.paginatedFetcher,
    this.filters,
    this.itemBuilder,
    this.initialCursor,
    this.initialHasMore = false,
    this.initialError,
    required this.onConfirmed,
  });

  @override
  State<_DropdownBottomSheet<T>> createState() =>
      _DropdownBottomSheetState<T>();
}

class _DropdownBottomSheetState<T> extends State<_DropdownBottomSheet<T>> {
  static const Duration _searchDebounceDuration = Duration(milliseconds: 400);
  static const double _scrollLoadMoreThreshold = 200.0;

  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  /// Increments per request so stale async responses can be discarded.
  /// Any response whose captured generation != current is ignored.
  int _requestGeneration = 0;

  late List<T> _items;
  late Set<T> _selected;
  late Set<T> _disabledItemsSet;

  bool _loading = false;
  bool _loadingMore = false;
  String? _cursor;
  bool _hasMore = false;
  String _searchQuery = "";
  bool _isSearchOpen = false;
  String? _initialError;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    _selected = Set<T>.from(widget.initialSelected);
    _cursor = widget.initialCursor;
    _hasMore = widget.initialHasMore;
    _initialError = widget.initialError;
    _disabledItemsSet = widget.disabledItems.toSet();

    _scrollController.addListener(_onScroll);
    _syncSelectedWithItems(widget.initialItems);

    if (widget.paginatedFetcher != null && _initialError == null) {
      _loadInitial();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // -------- Data sync --------

  List<T> _orderWithInitialSelectedAtTop(List<T> source) {
    if (widget.initialSelected.isEmpty) return List<T>.from(source);
    final selectedSet = widget.initialSelected.toSet();
    final selectedList = <T>[];
    final unselectedList = <T>[];

    for (final item in source) {
      if (selectedSet.contains(item)) {
        selectedList.add(item);
      } else {
        unselectedList.add(item);
      }
    }
    return [...selectedList, ...unselectedList];
  }

  void _syncSelectedWithItems(List<T> newItems) {
    final ordered = _orderWithInitialSelectedAtTop(newItems);
    if (_selected.isEmpty) {
      _items = ordered;
      return;
    }
    final incoming = ordered.toSet();
    final missingSelected = <T>[
      for (final sel in _selected)
        if (!incoming.contains(sel)) sel,
    ];
    _items = missingSelected.isEmpty
        ? ordered
        : [...missingSelected, ...ordered];
  }

  // -------- Pagination --------

  void _onScroll() {
    if (_loading || _loadingMore || !_hasMore) return;
    final pos = _scrollController.position;
    if (pos.pixels >= pos.maxScrollExtent - _scrollLoadMoreThreshold) {
      _loadMore();
    }
  }

  Future<void> _loadInitial() async {
    final fetcher = widget.paginatedFetcher;
    if (fetcher == null) return;

    final generation = ++_requestGeneration;

    setState(() {
      _loading = true;
      _initialError = null;
      _loadMoreError = null;
    });
    _cursor = null;
    _hasMore = false;

    try {
      final res = await fetcher(
        cursor: null,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        filters: widget.filters,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        _syncSelectedWithItems(res.items);
        _hasMore = res.nextCursor != null;
        _cursor = res.nextCursor;
      });
    } catch (e) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() => _initialError = e.toString());
    } finally {
      if (mounted && generation == _requestGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadMore() async {
    final fetcher = widget.paginatedFetcher;
    if (fetcher == null || _loadingMore || !_hasMore) return;

    // Bound to the current session; if a new search happens mid-flight
    // _requestGeneration advances and this response is discarded.
    final generation = _requestGeneration;

    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });

    try {
      final res = await fetcher(
        cursor: _cursor,
        search: _searchQuery.isEmpty ? null : _searchQuery,
        filters: widget.filters,
      );
      if (!mounted || generation != _requestGeneration) return;
      setState(() {
        final existing = _items.toSet();
        for (final item in res.items) {
          if (existing.add(item)) _items.add(item);
        }
        _hasMore = res.nextCursor != null;
        _cursor = res.nextCursor;
      });
    } catch (e) {
      if (!mounted || generation != _requestGeneration) return;
      setState(() => _loadMoreError = e.toString());
    } finally {
      if (mounted && generation == _requestGeneration) {
        setState(() => _loadingMore = false);
      }
    }
  }

  // -------- Search --------

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounceDuration, () => _performSearch(value));
  }

  Future<void> _performSearch(String value) async {
    _searchQuery = value;
    final trimmed = value.trim();

    // 1. Server-paginated search
    if (widget.paginatedFetcher != null) {
      await _loadInitial();
      return;
    }

    // 2. Custom async search
    if (widget.onSearch != null) {
      if (trimmed.isEmpty) {
        if (mounted) {
          setState(() => _syncSelectedWithItems(widget.initialItems));
        }
        return;
      }
      final generation = ++_requestGeneration;
      setState(() {
        _loading = true;
        _initialError = null;
      });
      try {
        final results = await widget.onSearch!(value);
        if (!mounted || generation != _requestGeneration) return;
        setState(() => _syncSelectedWithItems(results));
      } catch (e) {
        if (!mounted || generation != _requestGeneration) return;
        setState(() => _initialError = e.toString());
      } finally {
        if (mounted && generation == _requestGeneration) {
          setState(() => _loading = false);
        }
      }
      return;
    }

    // 3. Local in-memory search using DropdownSearchRanker
    if (mounted) {
      setState(() {});
    }
  }

  static const int _paginatedSearchThreshold = 20;

  bool get _showSearch {
    if (widget.paginatedFetcher != null) {
      return _items.length > _paginatedSearchThreshold;
    }
    return true;
  }

  List<T> get _presentationItems {
    return DropdownSearchRanker.rankItems<T>(
      items: _items,
      query: _searchQuery,
      labelExtractor: widget.labelBuilder,
      descriptionExtractor: widget.descriptionBuilder,
    );
  }

  // -------- Selection helpers --------

  Iterable<T> get _selectableItems =>
      _items.where((item) => !_disabledItemsSet.contains(item));

  bool get _isAllSelected {
    final selectable = _selectableItems;
    if (selectable.isEmpty) return false;
    return selectable.every(_selected.contains);
  }

  void _toggleAll() {
    final selectable = _selectableItems.toList(growable: false);
    if (selectable.isEmpty) return;
    setState(() {
      if (_isAllSelected) {
        _selected.removeAll(selectable);
      } else {
        _selected.addAll(selectable);
      }
    });
  }

  // -------- Build --------

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final targetMaxHeight = screenHeight * (_isSearchOpen ? 0.75 : 0.60);

    return AppBottomSheet(
      title: widget.label,
      subtitle: widget.hint ?? "Select from the options below",
      trailing: _showSearch
          ? IconButton(
              icon: Icon(
                _isSearchOpen ? Icons.search_off_rounded : Icons.search_rounded,
                color: _isSearchOpen
                    ? AppColors.primary(context)
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              tooltip: _isSearchOpen ? "Close Search" : "Search Options",
              onPressed: () {
                setState(() {
                  _isSearchOpen = !_isSearchOpen;
                  if (!_isSearchOpen) {
                    _searchCtrl.clear();
                    _performSearch("");
                  }
                });
              },
            )
          : null,
      child: AnimatedContainer(
        duration: AppDurations.medium,
        curve: Curves.easeInOut,
        constraints: BoxConstraints(maxHeight: targetMaxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_showSearch && _isSearchOpen) ...[
              AppTextField(
                controller: _searchCtrl,
                hintText: "Search ${widget.label.toLowerCase()}...",
                prefixIcon: const Icon(Icons.search),
                hasClearIcon: true,
                onChanged: _onSearchChanged,
                hasBottomMargin: false,
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
            Flexible(
              child: AnimatedSwitcher(
                duration: AppDurations.medium,
                child: _buildContent(),
              ),
            ),
            if (widget.isMultiSelect)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.lg),
                child: AppButton(
                  label: "Done",
                  onPressed: () {
                    widget.onConfirmed(
                      _selected,
                      _items,
                      _cursor,
                      _hasMore,
                      _searchQuery.isEmpty,
                    );
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_loading && _items.isEmpty) {
      return const Center(
        key: ValueKey('dropdown-loading'),
        child: CircularProgressIndicator(),
      );
    }

    if (_initialError != null && _items.isEmpty) {
      return Center(
        key: const ValueKey('dropdown-error'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: AppIconSize.xxl,
                color: AppColors.error(context),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppText.titleLarge(
                "Failed to load options",
                color: AppColors.onSurface(context),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _initialError!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium(
                  context,
                )?.copyWith(color: AppColors.onSurfaceVariant(context)),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: "Retry", onPressed: _loadInitial),
            ],
          ),
        ),
      );
    }

    final presentationItems = _presentationItems;

    if (_items.isEmpty || presentationItems.isEmpty) {
      if (_searchQuery.trim().isNotEmpty) {
        return Center(
          key: const ValueKey('dropdown-search-empty'),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.search_off_rounded,
                  size: AppIconSize.xl,
                  color: AppColors.onSurfaceVariant(
                    context,
                  ).withValues(alpha: 0.6),
                ),
                const SizedBox(height: AppSpacing.md),
                AppText.titleMedium(
                  "No matching options",
                  color: AppColors.onSurface(context),
                  fontWeight: FontWeight.w600,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xs),
                AppText.bodySmall(
                  'No options match "${_searchQuery.trim()}". Try searching with a different keyword.',
                  color: AppColors.onSurfaceVariant(context),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }
      return Center(
        key: const ValueKey('dropdown-empty'),
        child: AppText.labelSmall(
          "No options available",
          color: AppColors.onSurfaceVariant(context),
        ),
      );
    }

    return _buildList(presentationItems);
  }

  Widget _buildList(List<T> presentationItems) {
    final hasAllOption =
        widget.isMultiSelect && widget.paginatedFetcher == null;
    final showLoadingMore = _loadingMore;
    final showLoadMoreError = _loadMoreError != null;
    final showEndText = !_hasMore && widget.paginatedFetcher != null;

    var extraItems = 0;
    if (hasAllOption) extraItems++;
    if (showLoadingMore || showLoadMoreError || showEndText) extraItems++;

    // Keep option order stable while selecting.
    // When search is active, matching options are dynamically ranked by relevance.

    return ListView.separated(
      controller: _scrollController,
      shrinkWrap: true,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: presentationItems.length + extraItems,
      separatorBuilder: (_, _) =>
          const SizedBox(height: AppSpacing.sm + AppSpacing.xxs),
      itemBuilder: (context, index) {
        var adjustedIndex = index;

        if (hasAllOption) {
          if (index == 0) return _buildAllOption();
          adjustedIndex = index - 1;
        }

        if (adjustedIndex == presentationItems.length) {
          if (showLoadingMore) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (showLoadMoreError) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: InkWell(
                onTap: _loadMore,
                borderRadius: AppRadius.md,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.md,
                    horizontal: AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.error(context)),
                    borderRadius: AppRadius.md,
                    color: AppColors.error(context).withValues(alpha: 0.05),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.refresh,
                        color: AppColors.error(context),
                        size: AppIconSize.xs + 2,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        "Failed to load more. Tap to retry.",
                        style: AppTextStyles.labelMedium(context)?.copyWith(
                          color: AppColors.error(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }
          if (showEndText) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(
                child: AppText.bodyMedium(
                  "You've reached the end",
                  color: AppColors.onSurface(context).withValues(alpha: 0.5),
                ),
              ),
            );
          }
        }

        final item = presentationItems[adjustedIndex];
        final selected = _selected.contains(item);
        final disabled = _disabledItemsSet.contains(item);

        void onTap() {
          if (disabled) return;
          setState(() {
            if (widget.isMultiSelect) {
              _selected.contains(item)
                  ? _selected.remove(item)
                  : _selected.add(item);
            } else {
              _selected
                ..clear()
                ..add(item);
            }
          });
          if (!widget.isMultiSelect) {
            widget.onConfirmed(
              _selected,
              _items,
              _cursor,
              _hasMore,
              _searchQuery.isEmpty,
            );
            Navigator.pop(context);
          }
        }

        // Keys help the framework reuse element state when the sort order
        // changes (e.g. when an item becomes selected).
        if (widget.itemBuilder != null) {
          return KeyedSubtree(
            key: ValueKey(item),
            child: widget.itemBuilder!(context, item, selected, onTap),
          );
        }

        return AppDropdownOptionCard<T>(
          key: ValueKey(item),
          item: item,
          title: widget.labelBuilder(item),
          description: widget.descriptionBuilder?.call(item),
          leading: widget.leadingBuilder?.call(item),
          trailing: widget.trailingBuilder?.call(item),
          color: widget.colorBuilder?.call(item),
          isSelected: selected,
          isDisabled: disabled,
          onTap: onTap,
        );
      },
    );
  }

  Widget _buildAllOption() {
    return AppDropdownOptionCard<T>(
      key: const ValueKey('__all__'),
      title: "All",
      isSelected: _isAllSelected,
      isDisabled: false,
      onTap: _toggleAll,
    );
  }
}

class AppDropdownOptionCard<T> extends StatelessWidget {
  final T? item;
  final String title;
  final String? description;
  final dynamic leading;
  final Widget? trailing;
  final Color? color;
  final bool isSelected;
  final bool isDisabled;
  final VoidCallback onTap;

  const AppDropdownOptionCard({
    super.key,
    this.item,
    required this.title,
    this.description,
    this.leading,
    this.trailing,
    this.color,
    required this.isSelected,
    this.isDisabled = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = color ?? AppColors.primary(context);

    return AnimatedContainer(
      duration: AppDurations.fast,
      curve: Curves.easeInOut,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isSelected
            ? themeColor.withValues(alpha: 0.08)
            : AppColors.surface(context),
        borderRadius: AppRadius.md,
        border: Border.all(
          color: isSelected ? themeColor : AppColors.outlineVariant(context),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          borderRadius: AppRadius.md,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null) ...[
                  AppAvatar(
                    source: leading,
                    size: AppAvatarSize.sm,
                    isCircular: false,
                    color: themeColor,
                  ),
                  const SizedBox(width: AppSpacing.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.titleSmall(context)?.copyWith(
                          color: isDisabled
                              ? AppColors.outline(context)
                              : isSelected
                              ? themeColor
                              : AppColors.onSurface(context),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : description != null && description!.isNotEmpty
                              ? FontWeight.bold
                              : FontWeight.w500,
                        ),
                      ),
                      if (description != null && description!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xxs),
                        AppText.bodySmall(
                          description!,
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                trailing ??
                    AnimatedSwitcher(
                      duration: AppDurations.fast,
                      transitionBuilder: (child, animation) =>
                          ScaleTransition(scale: animation, child: child),
                      child: isSelected
                          ? Icon(
                              Icons.check_circle_rounded,
                              key: const ValueKey('checked'),
                              color: themeColor,
                              size: AppIconSize.sm + 2,
                            )
                          : Icon(
                              Icons.radio_button_off_rounded,
                              key: const ValueKey('unchecked'),
                              color: AppColors.outline(context),
                              size: AppIconSize.sm + 2,
                            ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// PURE RANKED SEARCH UTILITY
// ---------------------------------------------------------------------------
enum SearchMatchTier {
  exact(0),
  prefix(1),
  wordPrefix(2),
  contains(3),
  fuzzy(4),
  none(5);

  final int priority;

  const SearchMatchTier(this.priority);
}

class RankedItem<T> {
  final T item;
  final SearchMatchTier tier;
  final int originalIndex;

  const RankedItem({
    required this.item,
    required this.tier,
    required this.originalIndex,
  });
}

class DropdownSearchRanker {
  const DropdownSearchRanker._();

  static String normalize(String value) {
    return value.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static SearchMatchTier evaluateMatch(String value, String query) {
    final text = normalize(value);
    final q = normalize(query);

    if (text.isEmpty || q.isEmpty) {
      return SearchMatchTier.none;
    }

    // ------------------------------------------------------------
    // 1. Exact
    // ------------------------------------------------------------

    if (text == q) {
      return SearchMatchTier.exact;
    }

    // ------------------------------------------------------------
    // 2. Full string prefix
    // ------------------------------------------------------------

    if (text.startsWith(q)) {
      return SearchMatchTier.prefix;
    }

    // ------------------------------------------------------------
    // 3. Word prefix
    // ------------------------------------------------------------

    final words = text.split(' ');

    for (final word in words) {
      if (word.startsWith(q)) {
        return SearchMatchTier.wordPrefix;
      }
    }

    // ------------------------------------------------------------
    // 4. Contains
    // ------------------------------------------------------------

    if (text.contains(q)) {
      return SearchMatchTier.contains;
    }

    // ------------------------------------------------------------
    // 5. Fuzzy
    // ------------------------------------------------------------

    if (_fuzzyMatch(text, q)) {
      return SearchMatchTier.fuzzy;
    }

    return SearchMatchTier.none;
  }

  static bool _fuzzyMatch(String text, String query) {
    // Don't fuzzy-match extremely short queries.
    if (query.length < 3) {
      return false;
    }

    // Check each word independently.
    final words = text.split(' ');

    for (final word in words) {
      // Example:
      //
      // peanuts
      // p n u t s
      //
      // => true
      if (_isSubsequence(word, query)) {
        return true;
      }

      // Typo tolerance.
      if (_levenshtein(word, query) <= _allowedDistance(query)) {
        return true;
      }
    }

    return false;
  }

  static bool _isSubsequence(String text, String query) {
    if (query.length > text.length) {
      return false;
    }

    var queryIndex = 0;

    for (var i = 0; i < text.length; i++) {
      if (text[i] == query[queryIndex]) {
        queryIndex++;

        if (queryIndex == query.length) {
          return true;
        }
      }
    }

    return false;
  }

  static int _allowedDistance(String query) {
    if (query.length <= 3) {
      return 1;
    }

    if (query.length <= 6) {
      return 2;
    }

    return 2;
  }

  static int _levenshtein(String a, String b) {
    if (a == b) {
      return 0;
    }

    if (a.isEmpty) {
      return b.length;
    }

    if (b.isEmpty) {
      return a.length;
    }

    final previous = List<int>.generate(b.length + 1, (index) => index);

    for (var i = 0; i < a.length; i++) {
      var diagonal = previous[0];
      previous[0] = i + 1;

      for (var j = 0; j < b.length; j++) {
        final above = previous[j + 1];

        final cost = a[i] == b[j] ? 0 : 1;

        previous[j + 1] = [
          previous[j] + 1,
          previous[j + 1] + 1,
          diagonal + cost,
        ].reduce((min, value) => value < min ? value : min);

        diagonal = above;
      }
    }

    return previous[b.length];
  }

  static List<T> rankItems<T>({
    required List<T> items,
    required String query,
    required String Function(T item) labelExtractor,
    String? Function(T item)? descriptionExtractor,
  }) {
    final normalizedQuery = normalize(query);

    // No search.
    // NEVER reorder the original options.
    if (normalizedQuery.isEmpty) {
      return List<T>.from(items);
    }

    final ranked = <RankedItem<T>>[];

    for (var index = 0; index < items.length; index++) {
      final item = items[index];

      var bestTier = evaluateMatch(labelExtractor(item), normalizedQuery);

      // Also search description if provided.
      if (descriptionExtractor != null) {
        final description = descriptionExtractor(item);

        if (description != null && description.trim().isNotEmpty) {
          final descriptionTier = evaluateMatch(description, normalizedQuery);

          if (descriptionTier.priority < bestTier.priority) {
            bestTier = descriptionTier;
          }
        }
      }

      if (bestTier == SearchMatchTier.none) {
        continue;
      }

      ranked.add(
        RankedItem<T>(item: item, tier: bestTier, originalIndex: index),
      );
    }

    // IMPORTANT:
    //
    // 1. Better match first.
    // 2. Original order for equal matches.
    ranked.sort((a, b) {
      final tierResult = a.tier.priority.compareTo(b.tier.priority);

      if (tierResult != 0) {
        return tierResult;
      }

      return a.originalIndex.compareTo(b.originalIndex);
    });

    return ranked.map((item) => item.item).toList(growable: false);
  }
}
