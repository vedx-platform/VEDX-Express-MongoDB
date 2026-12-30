import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/icon_size.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/core/pagination/pagination_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/popup.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/text_field.dart';
import 'package:vedx_frontend/shared/enums/sort_order_enum.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';
import 'package:vedx_frontend/shared/widgets/pattern_background.dart';
import 'package:vedx_frontend/shared/widgets/shimmer_card.dart';

// ============================================================================
// TYPEDEF
// ============================================================================

typedef GenericListItemBuilder<T> =
    Widget Function(BuildContext context, T item, int index);

// ============================================================================
// WIDGET
// ============================================================================

class AppGenericListPage<T> extends StatefulWidget {
  // --------------------------------------------------------------------------
  // PROPERTIES
  // --------------------------------------------------------------------------

  final PaginationController<T> controller;
  final GenericListItemBuilder<T> itemBuilder;
  final String title;
  final String? subtitle;
  final EdgeInsets? padding;

  final bool enableSearch;
  final bool enableSorting;
  final List<Widget>? filters;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  /// ✅ NEW: Sliver App Bar variant parameters
  final bool isSliver;
  final PatternType pattern;
  final Widget? illustration;
  final IllustrationAlignment illustrationAlignment;

  // --------------------------------------------------------------------------
  // CONSTRUCTOR
  // --------------------------------------------------------------------------

  const AppGenericListPage({
    super.key,
    required this.controller,
    required this.itemBuilder,
    required this.title,
    this.subtitle,
    this.padding,
    this.enableSearch = true,
    this.enableSorting = true,
    this.filters,
    this.actions,
    this.floatingActionButton,
    this.isSliver = true,
    this.pattern = PatternType.starField,
    this.illustration,
    this.illustrationAlignment = IllustrationAlignment.bottom,
  });

  @override
  State<AppGenericListPage<T>> createState() => _AppGenericListPageState<T>();
}

class _AppGenericListPageState<T> extends State<AppGenericListPage<T>> {
  late final ScrollController _scrollController;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (widget.controller.isLoading ||
        widget.controller.isLoadingMore ||
        !widget.controller.hasMore.value) {
      return;
    }

    final metrics = _scrollController.position;
    if (metrics.pixels <= 0) return;

    // Trigger loadMore if within a safe threshold of the bottom
    if (metrics.pixels >= metrics.maxScrollExtent - 500.0) {
      widget.controller.loadMore();
    }
  }

  /// Toggles search bar state and resets active search query on cancel/close
  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        widget.controller.textController.clear();
        widget.controller.setSearch('');
      }
    });
  }

  // --------------------------------------------------------------------------
  // BUILD
  // --------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (widget.isSliver) {
      return AppScaffold(
        floatingActionButton: widget.floatingActionButton,
        body: RefreshIndicator(
          onRefresh: widget.controller.loadInitial,
          color: AppColors.primary(context),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              AppAppBar(
                isSliver: true,
                title: widget.title,
                subtitle: widget.subtitle,
                pattern: widget.pattern,
                illustration: widget.illustration,
                illustrationAlignment: widget.illustrationAlignment,
                titleWidget: _isSearching ? _buildSearchField() : null,
                leading: _isSearching ? _buildSearchCloseButton() : null,
                actions: _isSearching ? [] : _buildActions(),
              ),
              if (widget.filters != null && widget.filters!.isNotEmpty)
                _buildFilter(context),
              const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
              ..._buildContentSlivers(),
            ],
          ),
        ),
      );
    }

    return AppScaffold(
      appBar: AppAppBar(
        title: widget.title,
        subtitle: widget.subtitle,
        centerTitle: false,
        titleWidget: _isSearching ? _buildSearchField() : null,
        leading: _isSearching ? _buildSearchCloseButton() : null,
        actions: _isSearching ? [] : _buildActions(),
        elevation: 0,
      ),
      floatingActionButton: widget.floatingActionButton,
      body: RefreshIndicator(
        onRefresh: widget.controller.loadInitial,
        color: AppColors.primary(context),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            if (widget.filters != null && widget.filters!.isNotEmpty)
              _buildFilter(context),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),
            ..._buildContentSlivers(),
          ],
        ),
      ),
    );
  }

  // ==========================================================================
  // APP BAR SEARCH & ACTIONS METHODS
  // ==========================================================================

  Widget _buildSearchField() {
    final isSliver = widget.isSliver;

    return Container(
      height: 40,
      margin: const EdgeInsets.only(right: AppSpacing.sm),
      child: AppTextField(
        controller: widget.controller.textController,
        onChanged: widget.controller.setSearch,
        autofocus: true,
        hintText: "Search ${widget.title}...",

        prefixIcon: Icon(
          Icons.search_rounded,
          color: isSliver ? Colors.white : AppColors.onSurfaceVariant(context),
          size: 20,
        ),
        hasClearIcon: true,
        hasBottomMargin: false,
      ),
    );
  }

  Widget _buildSearchCloseButton() {
    final isSliver = widget.isSliver;
    final iconColor = isSliver ? Colors.white : AppColors.onSurface(context);

    return IconButton(
      onPressed: _toggleSearch,
      icon: Icon(
        Icons.arrow_back_rounded,
        color: iconColor,
        size: AppIconSize.md,
      ),
    );
  }

  List<Widget> _buildActions() {
    final isSliver = widget.isSliver;
    final iconColor = isSliver ? Colors.white : AppColors.onSurface(context);

    return [
      if (widget.actions != null) ...widget.actions!,
      if (widget.enableSorting) _buildSortMenu(iconColor),
      if (widget.enableSearch)
        IconButton(
          tooltip: "Search",
          onPressed: _toggleSearch,
          icon: isSliver
              ? GlassContainer(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  child: Icon(Icons.search_rounded, color: iconColor, size: 20),
                )
              : Icon(
                  Icons.search_rounded,
                  color: iconColor,
                  size: AppIconSize.md,
                ),
        ),
    ];
  }

  // ==========================================================================
  // SORT MENU SECTION
  // ==========================================================================

  Widget _buildSortMenu(Color iconColor) {
    final isSliver = widget.isSliver;

    return Obx(() {
      return AppPopup<SortOrder>(
        tooltip: "Sort",
        initialValue: widget.controller.sortOrder.value,
        offset: const Offset(0, 40),
        onSelected: widget.controller.setSortOrder,
        itemBuilder: (_) => [
          AppPopupMenuItem(
            value: SortOrder.desc,
            label: "Newest first",
            icon: widget.controller.sortOrder.value == SortOrder.desc
                ? Icons.check_rounded
                : null,
          ),
          AppPopupMenuItem(
            value: SortOrder.asc,
            label: "Oldest first",
            icon: widget.controller.sortOrder.value == SortOrder.asc
                ? Icons.check_rounded
                : null,
          ),
        ],
        child: isSliver
            ? GlassContainer(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Icon(Icons.sort_rounded, color: iconColor, size: 20),
              )
            : Icon(Icons.sort_rounded, color: iconColor, size: AppIconSize.md),
      );
    });
  }

  // ==========================================================================
  // FILTERS SECTION
  // ==========================================================================

  Widget _buildFilter(BuildContext context) {
    return SliverToBoxAdapter(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface(context),
          border: Border(
            bottom: BorderSide(
              color: AppColors.outlineVariant(context),
              width: 1,
            ),
          ),
        ),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                Icons.tune_rounded,
                size: 20,
                color: AppColors.onSurfaceVariant(context),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (widget.filters != null)
                for (int i = 0; i < widget.filters!.length; i++) ...[
                  widget.filters![i],
                  if (i != widget.filters!.length - 1)
                    const SizedBox(width: AppSpacing.xs),
                ],
              // Clear all filters shortcut
              Obx(() {
                if (widget.controller.filters.isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: TextButton(
                    onPressed: widget.controller.clearFilters,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.xs,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: AppText.bodyMedium(
                      "Clear all",
                      color: AppColors.primary(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================================
  // CONTENT SECTION
  // ==========================================================================

  Iterable<Widget> _buildContentSlivers() {
    return [
      Obx(() {
        // 1️⃣ Initial loading
        if (widget.controller.isInitialLoading) {
          return SliverToBoxAdapter(
            child: AppShimmerCard(
              quantity: 10,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            ),
          );
        }

        // 2️⃣ Error state
        if (widget.controller.hasError && widget.controller.items.isEmpty) {
          final isForbidden = widget.controller.errorStatusCode.value == 403;

          if (isForbidden) {
            return SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: AppStateView(
                    type: AppStateViewType.noPermission,
                    title: "Access Denied",
                    subtitle: widget.controller.error.value,
                    action: AppButton(
                      onPressed: () => NavigationUtils.pop(context),
                      label: "Go Back",
                      leading: Icons.arrow_back,
                    ),
                  ),
                ),
              ),
            );
          }

          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: AppStateView(
                  type: AppStateViewType.error,
                  title: "Something went wrong",
                  subtitle: widget.controller.error.value,
                  action: AppButton(
                    onPressed: widget.controller.loadInitial,
                    label: "Retry",
                    leading: Icons.refresh,
                  ),
                ),
              ),
            ),
          );
        }

        // 3️⃣ Empty state
        if (!widget.controller.isLoading && widget.controller.items.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                child: AppStateView(
                  type: AppStateViewType.noData,
                  title: "No data found",
                  subtitle: "Try adjusting search or filters",
                  action: AppButton(
                    onPressed: widget.controller.loadInitial,
                    label: "Refresh",
                    leading: Icons.refresh,
                  ),
                ),
              ),
            ),
          );
        }

        // 4️⃣ Data list + load more
        return SliverList.builder(
          itemCount: widget.controller.items.length + 1,
          itemBuilder: (context, index) {
            if (index == widget.controller.items.length) {
              return _buildLoadMore();
            }

            final item = widget.controller.items[index];
            Key? itemKey;
            try {
              final id = (item as dynamic).id;
              if (id != null) {
                itemKey = ValueKey(id);
              }
            } catch (_) {
              itemKey = ValueKey(item.hashCode);
            }

            return Padding(
              key: itemKey,
              padding:
                  widget.padding ??
                  const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: widget.itemBuilder(context, item, index),
            );
          },
        );
      }),
    ];
  }

  // ==========================================================================
  // LOAD MORE SECTION
  // ==========================================================================

  Widget _buildLoadMore() {
    // Note: We don't need Obx here because the parent _buildContentSlivers
    // is already an Obx that reacts to widget.controller changes.
    if (widget.controller.items.isEmpty) {
      return const SizedBox.shrink();
    }

    if (!widget.controller.hasMore.value) {
      return _buildEndOfListIndicator();
    }

    if (widget.controller.isLoadingMore) {
      return _buildLoadingMoreIndicator();
    }

    return const SizedBox(height: AppSpacing.xl);
  }

  Widget _buildEndOfListIndicator() {
    final count = widget.controller.items.length;
    final label = '$count ${count == 1 ? 'item' : 'items'} loaded';

    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.xl,
        horizontal: AppSpacing.lg,
      ),
      child: Column(
        children: [
          // Divider with centered badge
          Row(
            children: [
              Expanded(child: _buildFadeDivider(fromRight: false)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.onSurface(context).withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 13,
                        color: AppColors.onSurface(
                          context,
                        ).withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 5),
                      AppText.labelSmall(
                        label,
                        color: AppColors.onSurface(
                          context,
                        ).withValues(alpha: 0.45),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(child: _buildFadeDivider(fromRight: true)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          // Subtitle
          AppText.bodySmall(
            "You've reached the end",
            color: AppColors.onSurface(context).withValues(alpha: 0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildFadeDivider({required bool fromRight}) {
    return Container(
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: fromRight ? Alignment.centerLeft : Alignment.centerRight,
          end: fromRight ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            AppColors.outlineVariant(context),
            AppColors.outlineVariant(context).withValues(alpha: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingMoreIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.onSurface(context).withValues(alpha: 0.35),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText.bodySmall(
            'Loading more...',
            color: AppColors.onSurface(context).withValues(alpha: 0.35),
          ),
        ],
      ),
    );
  }
}
