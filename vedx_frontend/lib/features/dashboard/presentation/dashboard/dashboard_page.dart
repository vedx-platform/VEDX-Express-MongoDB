import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/features/chat/presentation/chat/chat_page.dart';
import 'package:vedx_frontend/features/dashboard/presentation/dashboard/dashboard_controller.dart';
import 'package:vedx_frontend/features/explore/presentation/explore/explore_page.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_page.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_page.dart';
import 'package:vedx_frontend/shared/components/bottom_navigation_bar.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';

class DashboardPage extends GetView<DashboardController> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (controller.currentIndex.value != 0) {
          controller.changeTab(0);
          return;
        }

        final shouldExit = await AppDialog.showConfirm(
          context: context,
          title: "Exit App",
          content: "Are you sure you want to exit the app?",
          confirmText: "Exit",
          cancelText: "Cancel",
          icon: Icons.exit_to_app_rounded,
        );

        if (shouldExit == true) {
          SystemNavigator.pop();
        }
      },
      child: AppScaffold(
        body: Obx(
          () => IndexedStack(
            index: controller.currentIndex.value,
            children: [
              _LazyTab(
                index: 0,
                currentIndex: controller.currentIndex.value,
                child: const HomePage(),
              ),
              _LazyTab(
                index: 1,
                currentIndex: controller.currentIndex.value,
                child: const ExplorePage(),
              ),
              _LazyTab(
                index: 2,
                currentIndex: controller.currentIndex.value,
                child: const ChatPage(),
              ),
              _LazyTab(
                index: 3,
                currentIndex: controller.currentIndex.value,
                child: const UserDetailsPage(),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Obx(
          () => AppBottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            style: AppBottomNavBarStyle.grounded,
            items: const [
              AppBottomNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Home',
              ),
              AppBottomNavItem(
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore_rounded,
                label: 'Explore',
              ),
              AppBottomNavItem(
                icon: Icons.chat_bubble_outline_rounded,
                activeIcon: Icons.chat_bubble_rounded,
                label: 'Chat',
              ),
              AppBottomNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 🔹 Simple Wrapper for Lazy Loading in IndexedStack
class _LazyTab extends StatefulWidget {
  final int index;
  final int currentIndex;
  final Widget child;

  const _LazyTab({
    required this.index,
    required this.currentIndex,
    required this.child,
  });

  @override
  State<_LazyTab> createState() => _LazyTabState();
}

class _LazyTabState extends State<_LazyTab> {
  bool _initialized = false;

  @override
  Widget build(BuildContext context) {
    if (widget.index == widget.currentIndex) {
      _initialized = true;
    }

    if (!_initialized) {
      return const SizedBox.shrink();
    }

    return widget.child;
  }
}
