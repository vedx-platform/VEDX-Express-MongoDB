import 'package:flutter/material.dart';

enum AppTabBarLayout { fill, scrollable }

class AppTabBar extends StatefulWidget {
  final List<String> tabTitles;
  final List<Widget>? tabContent;
  final List<IconData>? icons;

  final TabController? controller;
  final ValueChanged<int>? onTap;
  final int? selectedIndex;

  final AppTabBarLayout layout;

  final double? indicatorHeight;
  final Color? selectedColor;
  final Color? unselectedColor;
  final Color? indicatorColor;

  final TextStyle? labelStyle;
  final TextStyle? unselectedLabelStyle;
  final EdgeInsetsGeometry? labelPadding;

  const AppTabBar({
    super.key,
    required this.tabTitles,
    this.tabContent,
    this.icons,
    this.controller,
    this.onTap,
    this.selectedIndex,
    this.layout = AppTabBarLayout.fill,
    this.indicatorHeight,
    this.selectedColor,
    this.unselectedColor,
    this.indicatorColor,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.labelPadding,
  }) : assert(tabTitles.length > 0),
       assert(
         tabContent == null || tabTitles.length == tabContent.length,
         'tabTitles and tabContent must have the same length',
       ),
       assert(
         icons == null || icons.length == tabTitles.length,
         'icons and tabTitles must have the same length',
       ),
       assert(
         selectedIndex == null || selectedIndex >= 0,
         'selectedIndex cannot be negative',
       );

  @override
  State<AppTabBar> createState() => _AppTabBarState();
}

class _AppTabBarState extends State<AppTabBar>
    with SingleTickerProviderStateMixin {
  TabController? _internalController;

  TabController? get _controller =>
      widget.controller ??
      DefaultTabController.maybeOf(context) ??
      _internalController;

  @override
  void initState() {
    super.initState();

    if (widget.controller == null) {
      _createController();
    }
  }

  void _createController() {
    final index = (widget.selectedIndex ?? 0).clamp(
      0,
      widget.tabTitles.length - 1,
    );

    _internalController = TabController(
      length: widget.tabTitles.length,
      initialIndex: index,
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(covariant AppTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.controller == null &&
        widget.tabTitles.length != oldWidget.tabTitles.length) {
      final oldController = _internalController;
      final index = (oldController?.index ?? 0).clamp(
        0,
        widget.tabTitles.length - 1,
      );

      _internalController = TabController(
        length: widget.tabTitles.length,
        initialIndex: index,
        vsync: this,
      );

      oldController?.dispose();
      return;
    }

    final controller = _controller;

    if (controller != null &&
        widget.selectedIndex != null &&
        widget.selectedIndex != oldWidget.selectedIndex) {
      final index = widget.selectedIndex!.clamp(0, controller.length - 1);

      if (index != controller.index) {
        controller.animateTo(index);
      }
    }
  }

  @override
  void dispose() {
    _internalController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    if (controller == null || controller.length != widget.tabTitles.length) {
      return const SizedBox.shrink();
    }

    final isScrollable = widget.layout == AppTabBarLayout.scrollable;

    final tabBar = TabBar(
      controller: controller,
      onTap: widget.onTap,
      isScrollable: isScrollable,
      tabAlignment: isScrollable ? TabAlignment.start : TabAlignment.fill,
      indicatorColor: widget.indicatorColor,
      indicatorWeight: widget.indicatorHeight ?? 3,
      labelColor: widget.selectedColor,
      unselectedLabelColor: widget.unselectedColor,
      labelStyle: widget.labelStyle,
      unselectedLabelStyle: widget.unselectedLabelStyle,
      labelPadding: widget.labelPadding,
      tabs: List.generate(
        widget.tabTitles.length,
        (index) => Tab(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icons?[index] != null) ...[
                Icon(widget.icons![index], size: 20),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.tabTitles[index],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final content = widget.tabContent;

    if (content == null || content.isEmpty) {
      return tabBar;
    }

    return Column(
      children: [
        tabBar,
        Expanded(
          child: TabBarView(controller: controller, children: content),
        ),
      ],
    );
  }
}
