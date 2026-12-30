// home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/gradients.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/core/constants/asset_paths.dart';
import 'package:vedx_frontend/features/downloads/domain/enums/download_status.dart';
import 'package:vedx_frontend/features/downloads/domain/models/download_task.dart';
import 'package:vedx_frontend/features/downloads/services/download_service.dart';
import 'package:vedx_frontend/features/home/presentation/home/home_controller.dart';
import 'package:vedx_frontend/features/home/presentation/home/widgets/carrousel.dart';
import 'package:vedx_frontend/features/membership/data/models/my_active_membership_model.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/circular_progress.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';
import 'package:vedx_frontend/shared/widgets/pattern_background.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  static const List<String> _bannerAssets = <String>[
    AppAssetPaths.banner1,
    AppAssetPaths.banner2,
    AppAssetPaths.banner3,
    AppAssetPaths.banner4,
    AppAssetPaths.banner5,
  ];

  static const EdgeInsets _pageGutter = EdgeInsets.symmetric(
    horizontal: AppSpacing.lg,
  );

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      drawer: _HomeDrawer(controller: controller),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned.fill(child: AppBackdrop()),

          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: controller.refreshData,
              edgeOffset: kToolbarHeight,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: _HomeTopBar(controller: controller),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: _pageGutter.copyWith(top: AppSpacing.sm),
                      child: _Greeting(controller: controller),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: _pageGutter.copyWith(top: AppSpacing.lg),
                      child: const _HeroCarousel(images: _bannerAssets),
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppSpacing.lg),
                  ),
                  SliverPadding(
                    padding: _pageGutter.copyWith(bottom: AppSpacing.xxl),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate(const [
                        _SectionHeader(title: 'Today'),
                        SizedBox(height: AppSpacing.sm),
                        AttendanceSummaryCard(
                          presentPercent: 73.6,
                          presentDays: 23,
                          absentPercent: 26.4,
                          absentDays: 3,
                        ),
                        SizedBox(height: AppSpacing.xl),

                        _SectionHeader(title: 'Portals'),
                        SizedBox(height: AppSpacing.sm),
                        _PortalGrid(),
                        SizedBox(height: AppSpacing.xl),

                        _SectionHeader(title: 'Quick Actions'),
                        SizedBox(height: AppSpacing.sm),
                        _QuickActions(),
                        SizedBox(height: AppSpacing.xl),

                        _NavigationHubBanner(),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Bottom sheets (unchanged public API — call sites use HomePage.showXSheet)
  // ---------------------------------------------------------------------------

  static void showAccountSwitchSheet(
    BuildContext context,
    HomeController controller,
  ) {
    AppBottomSheet.show(
      context: context,
      title: 'Switch Account',
      subtitle: 'Manage or switch your active account context',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Obx(() {
            final u = controller.user.value;
            final name = u?.name ?? 'Current Account';
            final email =
                u?.email ?? (u?.username != null ? '@${u!.username}' : '');
            final avatarUrl = u?.avatarUrl;

            return AppCard(
              margin: EdgeInsets.zero,
              color: AppColors.primary(context).withValues(alpha: 0.08),
              border: Border.all(color: AppColors.primary(context), width: 1.2),
              child: Row(
                children: [
                  AppAvatar(
                    size: AppAvatarSize.md,
                    source: avatarUrl,
                    fallback: name,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.titleSmall(name, fontWeight: FontWeight.bold),
                        if (email.isNotEmpty)
                          AppText.labelSmall(
                            email,
                            color: AppColors.onSurfaceVariant(context),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary(context),
                    size: 22,
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Manage Accounts & Profiles',
            icon: Icons.manage_accounts_outlined,
            variant: AppButtonVariant.outlined,
            onPressed: () {
              NavigationUtils.pop(context);
              Get.toNamed(AppRoutes.common.accounts);
            },
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
      ),
    );
  }

  static void showMembershipSwitchSheet(
    BuildContext context,
    HomeController controller,
  ) {
    AppBottomSheet.show(
      context: context,
      title: 'Switch Membership',
      subtitle: 'Select an active membership to switch context',
      child: Obx(() {
        if (controller.isLoading.value) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        final memberships = controller.memberships;
        if (memberships.isEmpty) {
          return const AppStateView(
            type: AppStateViewType.noData,
            title: 'No active memberships found',
            subtitle:
                'You are not currently enrolled in any active organization membership.',
          );
        }

        final activeId = controller.activeMembership?.id;

        return ListView.separated(
          shrinkWrap: true,
          itemCount: memberships.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.md),
          itemBuilder: (ctx, i) {
            final m = memberships[i];
            return _MembershipTile(
              controller: controller,
              membership: m,
              isActive: m.id == activeId,
            );
          },
        );
      }),
    );
  }
}

// ---------------------------------------------------------------------------
// TOP BAR
// ---------------------------------------------------------------------------

class _HomeTopBar extends StatelessWidget {
  const _HomeTopBar({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          Builder(
            builder: (ctx) => _GlassIconButton(
              icon: Icons.menu_rounded,
              tooltip: 'Open menu',
              onTap: () => Scaffold.of(ctx).openDrawer(),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Obx(() {
              final membership = controller.activeMembership;
              if (membership == null) {
                // Reserve height so the bar never jumps when data arrives.
                return const SizedBox(height: 44);
              }
              return _MembershipPill(
                membership: membership,
                onTap: () =>
                    HomePage.showMembershipSwitchSheet(context, controller),
              );
            }),
          ),
          const SizedBox(width: AppSpacing.md),
          const _DownloadsButton(),
          const SizedBox(width: AppSpacing.sm),
          _GlassIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            onTap: () {
              // TODO: open notifications
            },
          ),
          const SizedBox(width: AppSpacing.sm),
          const _ThemeToggleButton(),
        ],
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;

    return Obx(() {
      final isDark = themeController.isDarkMode;

      return _GlassIconButton(
        icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        tooltip: isDark ? 'Switch to light mode' : 'Switch to dark mode',
        onTap: () {
          HapticFeedback.lightImpact();
          themeController.changeThemeMode(
            isDark ? ThemeMode.light : ThemeMode.dark,
          );
        },
      );
    });
  }
}

class _GlassIconButton extends StatelessWidget {
  const _GlassIconButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.hasBadge = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool hasBadge;

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.onSurface(context);

    final button = GlassContainer(
      shape: BoxShape.circle,
      onTap: onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.sm),
            child: Icon(icon, color: fg, size: 20),
          ),
          if (hasBadge)
            Positioned(
              right: 7,
              top: 7,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.redAccent,
                ),
              ),
            ),
        ],
      ),
    );

    return tooltip == null ? button : Tooltip(message: tooltip!, child: button);
  }
}

class _DownloadsButton extends StatelessWidget {
  const _DownloadsButton();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DownloadTask>>(
      stream: DownloadService.instance.tasksStream,
      initialData: DownloadService.instance.tasks,
      builder: (context, snapshot) {
        final list = snapshot.data ?? const <DownloadTask>[];
        final hasActive = list.any(
          (t) =>
              t.status == DownloadStatus.downloading ||
              t.status == DownloadStatus.pending,
        );
        return _GlassIconButton(
          icon: Icons.download_rounded,
          tooltip: 'Downloads',
          hasBadge: hasActive,
          onTap: () => Get.toNamed(AppRoutes.common.downloads),
        );
      },
    );
  }
}

class _MembershipPill extends StatelessWidget {
  const _MembershipPill({required this.membership, required this.onTap});

  final MyActiveMembershipModel membership;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final org = membership.organization;
    final fg = AppColors.onSurface(context);
    final muted = AppColors.onSurfaceVariant(context);

    return GlassContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xs,
      ),
      onTap: onTap,
      child: Row(
        children: [
          AppAvatar(
            size: AppAvatarSize.xs,
            source: org.logoUrl,
            fallback: org.name,
          ),
          const SizedBox(width: AppSpacing.xs + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                AppText.labelLarge(
                  org.name,
                  color: fg,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                AppText.labelSmall(
                  membership.role.category.label,
                  color: muted,
                  fontSize: 11,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xxs),
          Icon(Icons.keyboard_arrow_down_rounded, color: muted, size: 20),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// GREETING
// ---------------------------------------------------------------------------

class _Greeting extends StatelessWidget {
  const _Greeting({required this.controller});

  final HomeController controller;

  static String _salutation() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    if (hour < 21) return 'Good evening';
    return 'Good night';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Obx(() {
          final name = controller.user.value?.name ?? 'there';
          return AppText.headlineSmall(
            '${_salutation()}, $name 👋',
            color: AppColors.onSurface(context),
          );
        }),
        const SizedBox(height: AppSpacing.xxs),
        AppText.bodyMedium(
          "Here's what's happening today.",
          color: AppColors.onSurfaceVariant(context),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// HERO CAROUSEL
// ---------------------------------------------------------------------------

class _HeroCarousel extends StatelessWidget {
  const _HeroCarousel({required this.images});

  final List<String> images;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.lgValue),
      child: AppCarouselSliderWithIndicator(images: images),
    );
  }
}

// ---------------------------------------------------------------------------
// SECTION HEADER
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.onTap});

  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: AppText.titleMedium(title, fontWeight: FontWeight.w700),
        ),
        if (onTap != null)
          InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.smValue),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
              child: AppText.labelLarge(
                'See all',
                color: AppColors.primary(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// PORTAL GRID — 2 × 2
// ---------------------------------------------------------------------------

class _PortalSpec {
  const _PortalSpec({
    required this.icon,
    required this.label,
    required this.accent,
  });

  final IconData icon;
  final String label;
  final Color accent;
}

class _PortalGrid extends StatelessWidget {
  const _PortalGrid();

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);

    final items = <_PortalSpec>[
      _PortalSpec(
        icon: Icons.school_rounded,
        label: 'Academics',
        accent: primary,
      ),
      _PortalSpec(
        icon: Icons.people_alt_rounded,
        label: 'Students',
        accent: primary.withValues(alpha: 0.85),
      ),
      _PortalSpec(
        icon: Icons.badge_rounded,
        label: 'Staff',
        accent: primary.withValues(alpha: 0.72),
      ),
      _PortalSpec(
        icon: Icons.directions_bus_rounded,
        label: 'Transport',
        accent: primary.withValues(alpha: 0.62),
      ),
    ];

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _PortalTile(spec: items[0])),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _PortalTile(spec: items[1])),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(child: _PortalTile(spec: items[2])),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _PortalTile(spec: items[3])),
          ],
        ),
      ],
    );
  }
}

class _PortalTile extends StatelessWidget {
  const _PortalTile({required this.spec});

  final _PortalSpec spec;

  @override
  Widget build(BuildContext context) {
    final accent = spec.accent;

    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => Get.toNamed(AppRoutes.common.navigation),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs + 2),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(spec.icon, color: accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppText.labelLarge(
              spec.label,
              fontWeight: FontWeight.w700,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// QUICK ACTIONS
// ---------------------------------------------------------------------------

class _ActionSpec {
  const _ActionSpec({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.route,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String route;
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final success = AppColors.success(context);
    final warning = AppColors.warning(context);

    final actions = <_ActionSpec>[
      _ActionSpec(
        title: 'Attendance & Logs',
        subtitle: 'Mark daily attendance & review records',
        icon: Icons.assignment_turned_in_rounded,
        accent: success,
        route: AppRoutes.common.navigation,
      ),
      _ActionSpec(
        title: 'Announcements',
        subtitle: 'Official notices and campus updates',
        icon: Icons.campaign_rounded,
        accent: warning,
        route: AppRoutes.common.navigation,
      ),
      _ActionSpec(
        title: 'Account & Security',
        subtitle: 'Sessions, devices & linked accounts',
        icon: Icons.shield_outlined,
        accent: primary,
        route: AppRoutes.common.userSettings,
      ),
    ];

    return Column(
      children: [
        for (var i = 0; i < actions.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          _ActionRow(spec: actions[i]),
        ],
      ],
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.spec});

  final _ActionSpec spec;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => Get.toNamed(spec.route),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.xs + 2),
            decoration: BoxDecoration(
              color: spec.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppRadius.smValue),
            ),
            child: Icon(spec.icon, color: spec.accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.bodyMedium(spec.title, fontWeight: FontWeight.w700),
                const SizedBox(height: 2),
                AppText.labelSmall(
                  spec.subtitle,
                  color: AppColors.onSurfaceVariant(context),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.7),
            size: 20,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// NAVIGATION HUB BANNER
// ---------------------------------------------------------------------------

class _NavigationHubBanner extends StatelessWidget {
  const _NavigationHubBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: AppGradients.cosmicPop,
        borderRadius: BorderRadius.circular(AppRadius.lgValue),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary(context).withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.titleSmall(
                  'Explore all modules',
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.xxs),
                AppText.labelSmall(
                  'Academics, transport, attendance, exams and settings — in one place.',
                  color: Colors.white.withValues(alpha: 0.88),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Open Navigation Hub',
                  icon: Icons.arrow_forward_rounded,
                  variant: AppButtonVariant.filled,
                  size: AppButtonSize.small,
                  onPressed: () => Get.toNamed(AppRoutes.common.navigation),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(
            Icons.grid_view_rounded,
            color: Colors.white.withValues(alpha: 0.28),
            size: 56,
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// ATTENDANCE SUMMARY CARD
// ---------------------------------------------------------------------------

class AttendanceSummaryCard extends StatelessWidget {
  const AttendanceSummaryCard({
    super.key,
    required this.presentPercent,
    required this.presentDays,
    required this.absentPercent,
    required this.absentDays,
  });

  final double presentPercent;
  final int presentDays;
  final double absentPercent;
  final int absentDays;

  @override
  Widget build(BuildContext context) {
    final success = AppColors.success(context);
    final error = AppColors.error(context);
    final warning = AppColors.warning(context);

    return AppCard(
      margin: EdgeInsets.zero,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.event_available_rounded,
                    color: AppColors.primary(context),
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  AppText.titleSmall(
                    'Monthly record',
                    fontWeight: FontWeight.w700,
                  ),
                ],
              ),
              AppChip(
                label: '${presentPercent.toStringAsFixed(1)}% present',
                color: success,
                isPill: true,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              AppCircularProgress(
                size: 72,
                color: success,
                animation: true,
                strokeWidth: 6,
                value: (presentPercent / 100).clamp(0.0, 1.0),
                label: '${presentPercent.toStringAsFixed(1)}%',
                background: true,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  children: [
                    _StatRow(
                      label: 'Present days',
                      value: '$presentDays days',
                      color: success,
                      icon: Icons.check_circle_outline_rounded,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _StatRow(
                      label: 'Absent days',
                      value: '$absentDays days',
                      color: error,
                      icon: Icons.cancel_outlined,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _StatRow(
                      label: 'Holidays / leaves',
                      value: '4 days',
                      color: warning,
                      icon: Icons.date_range_outlined,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: color),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: AppText.bodySmall(
            label,
            color: AppColors.onSurfaceVariant(context),
          ),
        ),
        AppText.labelMedium(
          value,
          fontWeight: FontWeight.w700,
          color: AppColors.onSurface(context),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// MEMBERSHIP TILE (used by the switch sheet)
// ---------------------------------------------------------------------------

class _MembershipTile extends StatelessWidget {
  const _MembershipTile({
    required this.controller,
    required this.membership,
    required this.isActive,
  });

  final HomeController controller;
  final MyActiveMembershipModel membership;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final org = membership.organization;
    final primary = AppColors.primary(context);
    final surface = AppColors.surface(context);
    final outline = AppColors.outline(context);
    final muted = AppColors.onSurfaceVariant(context);

    return AppCard(
      margin: EdgeInsets.zero,
      color: isActive ? primary.withValues(alpha: 0.07) : surface,
      border: Border.all(
        color: isActive ? primary : outline,
        width: isActive ? 1.3 : 0.8,
      ),
      onTap: () => controller.switchMembership(context, membership.id),
      child: Row(
        children: [
          AppAvatar(
            size: AppAvatarSize.md,
            source: org.logoUrl ?? membership.avatarUrl,
            fallback: org.name.isNotEmpty ? org.name : '?',
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: AppText.titleSmall(
                        org.name,
                        fontWeight: FontWeight.w700,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (org.verified) ...[
                      const SizedBox(width: 4),
                      Icon(Icons.verified_rounded, color: primary, size: 15),
                    ],
                  ],
                ),
                if (org.code.isNotEmpty)
                  AppText.labelSmall(org.code, color: muted),
                const SizedBox(height: 4),
                if (membership.name.isNotEmpty)
                  _MembershipMeta(
                    icon: Icons.person_outline_rounded,
                    text: membership.name,
                  ),
                if (membership.role.name.isNotEmpty)
                  _MembershipMeta(
                    icon: Icons.badge_outlined,
                    text: membership.role.name,
                  ),
                if (membership.campus.name.isNotEmpty)
                  _MembershipMeta(
                    icon: Icons.location_on_outlined,
                    text: membership.campus.code.isNotEmpty
                        ? '${membership.campus.name} (${membership.campus.code})'
                        : membership.campus.name,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          if (isActive)
            Icon(Icons.check_circle_rounded, color: primary, size: 24)
          else
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: muted.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.swap_horiz_rounded, color: muted, size: 18),
            ),
        ],
      ),
    );
  }
}

class _MembershipMeta extends StatelessWidget {
  const _MembershipMeta({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        children: [
          Icon(icon, size: 13, color: AppColors.onSurfaceVariant(context)),
          const SizedBox(width: 4),
          Expanded(
            child: AppText.labelSmall(
              text,
              color: AppColors.onSurfaceVariant(context),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// DRAWER
// ---------------------------------------------------------------------------

class _HomeDrawer extends Drawer {
  const _HomeDrawer({required this.controller, super.key});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final drawerWidth = MediaQuery.of(context).size.width * 0.8;

    return Drawer(
      width: drawerWidth, // Flutter 3.7+ — 80% of screen width
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ColoredBox(
        color: AppColors.surface(context),
        child: Column(
          children: [
            _DrawerHeader(controller: controller),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: _DrawerNav(controller: controller),
              ),
            ),
            const _DrawerFooter(),
          ],
        ),
      ),
    );
  }
}

class _DrawerNav extends StatelessWidget {
  const _DrawerNav({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    void close() => NavigationUtils.pop(context);

    return Column(
      children: [
        const _DrawerSectionHeader(title: 'MAIN NAVIGATION'),
        _DrawerItem(
          icon: Icons.grid_view_rounded,
          label: 'Dashboard',
          isSelected: true,
          onTap: close,
        ),
        _DrawerItem(
          icon: Icons.school_rounded,
          label: 'Academics',
          onTap: close,
        ),
        _DrawerItem(
          icon: Icons.people_rounded,
          label: 'Students',
          onTap: close,
        ),
        _DrawerItem(
          icon: Icons.badge_rounded,
          label: 'Staff & Faculty',
          onTap: close,
        ),
        _DrawerItem(
          icon: Icons.directions_bus_rounded,
          label: 'Transport',
          onTap: close,
        ),
        _DrawerItem(
          icon: Icons.assignment_turned_in_rounded,
          label: 'Attendance',
          onTap: close,
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Divider(height: 1),
        ),

        const _DrawerSectionHeader(title: 'QUICK TOOLS'),
        _DrawerItem(
          icon: Icons.explore_rounded,
          label: 'Navigation Hub',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.common.navigation);
          },
        ),
        _DrawerItem(
          icon: Icons.download_rounded,
          label: 'Downloads',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.common.downloads);
          },
        ),

        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Divider(height: 1),
        ),

        const _DrawerSectionHeader(title: 'SETTINGS & ACCOUNT'),
        _DrawerItem(
          icon: Icons.switch_account_rounded,
          label: 'Switch Account',
          onTap: () {
            close();
            HomePage.showAccountSwitchSheet(context, controller);
          },
        ),
        _DrawerItem(
          icon: Icons.corporate_fare_rounded,
          label: 'Switch Membership',
          onTap: () {
            close();
            HomePage.showMembershipSwitchSheet(context, controller);
          },
        ),
        _DrawerItem(
          icon: Icons.person_outline_rounded,
          label: 'Account Settings',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.common.userSettings);
          },
        ),
        _DrawerItem(
          icon: Icons.devices_rounded,
          label: 'Devices & Sessions',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.auth.sessions);
          },
        ),
        _DrawerItem(
          icon: Icons.link_rounded,
          label: 'Linked Accounts',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.common.accounts);
          },
        ),
        _DrawerItem(
          icon: Icons.palette_outlined,
          label: 'Theme Settings',
          onTap: () {
            close();
            Get.toNamed(AppRoutes.common.themeSetting);
          },
        ),
      ],
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    final themeController = ThemeController.instance;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: AppColors.primary(context)),
      child: SafeArea(
        bottom: false,
        child: AppPatternBackground(
          pattern: PatternType.flowField,
          color: Colors.white.withValues(alpha: 0.25),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _BrandRow(themeController: themeController),
                const SizedBox(height: AppSpacing.sm + 2),
                Container(
                  height: 1,
                  width: double.infinity,
                  color: Colors.white.withValues(alpha: 0.18),
                ),
                const SizedBox(height: AppSpacing.md),
                _ActiveAccountSection(controller: controller),
                const SizedBox(height: AppSpacing.md),
                _ActiveMembershipSection(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandRow extends StatelessWidget {
  const _BrandRow({required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: SvgPicture.asset(
                'assets/branding/symbols/vedx_symbol.svg',
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
            SvgPicture.asset(
              'assets/branding/logos/vedx_logo_monochrome.svg',
              height: 22,
              fit: BoxFit.contain,
            ),
          ],
        ),
        Obx(() {
          final isDark = themeController.isDarkMode;
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: Colors.white,
                  size: 19,
                ),
                onPressed: () => themeController.changeThemeMode(
                  isDark ? ThemeMode.light : ThemeMode.dark,
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: const Icon(
                  Icons.settings_outlined,
                  color: Colors.white,
                  size: 19,
                ),
                onPressed: () {
                  NavigationUtils.pop(context);
                  Get.toNamed(AppRoutes.common.userSettings);
                },
              ),
            ],
          );
        }),
      ],
    );
  }
}

class _ActiveAccountSection extends StatelessWidget {
  const _ActiveAccountSection({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.labelSmall(
              'ACTIVE ACCOUNT',
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
            _HeaderAction(
              label: 'Switch',
              icon: Icons.swap_horiz_rounded,
              onTap: () {
                NavigationUtils.pop(context);
                HomePage.showAccountSwitchSheet(context, controller);
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Obx(() {
          final u = controller.user.value;
          final userName = u?.name ?? 'User';
          final userSub =
              u?.email ?? (u?.username != null ? '@${u!.username}' : '');
          return _ProfileCard(
            avatarUrl: u?.avatarUrl,
            fallback: userName,
            title: userName,
            subtitle: userSub,
            isVerified: u?.isVerified ?? false,
            trailingIcon: Icons.chevron_right_rounded,
            onTap: () {
              NavigationUtils.pop(context);
              if (u?.id != null) {
                Get.toNamed(AppRoutes.user.details(u!.id));
              }
            },
          );
        }),
      ],
    );
  }
}

class _ActiveMembershipSection extends StatelessWidget {
  const _ActiveMembershipSection({required this.controller});

  final HomeController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            AppText.labelSmall(
              'ACTIVE MEMBERSHIP',
              color: Colors.white.withValues(alpha: 0.85),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
            _HeaderAction(
              label: 'Switch',
              icon: Icons.unfold_more_rounded,
              onTap: () {
                NavigationUtils.pop(context);
                HomePage.showMembershipSwitchSheet(context, controller);
              },
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Obx(() {
          final membership = controller.activeMembership;
          final orgName =
              membership?.organization.name ?? membership?.name ?? 'Switch org';
          final roleLabel = membership?.role.category.label;

          return _ProfileCard(
            avatarUrl: membership?.organization.logoUrl,
            fallback: orgName,
            title: orgName,
            subtitle: roleLabel ?? '',
            trailingIcon: Icons.swap_vert_rounded,
            onTap: () {
              NavigationUtils.pop(context);
              HomePage.showMembershipSwitchSheet(context, controller);
            },
          );
        }),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs,
          vertical: AppSpacing.xxs,
        ),
        child: Row(
          children: [
            AppText.labelSmall(
              label,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(width: 2),
            Icon(icon, color: Colors.white, size: 14),
          ],
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.avatarUrl,
    required this.fallback,
    required this.title,
    required this.subtitle,
    required this.trailingIcon,
    required this.onTap,
    this.isVerified = false,
  });

  final String? avatarUrl;
  final String fallback;
  final String title;
  final String subtitle;
  final IconData trailingIcon;
  final VoidCallback onTap;
  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.mdValue),
        splashColor: Colors.white.withValues(alpha: 0.15),
        highlightColor: Colors.white.withValues(alpha: 0.08),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AppRadius.mdValue),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.22),
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              AppAvatar(
                size: AppAvatarSize.xs,
                source: avatarUrl,
                fallback: fallback,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: AppText.labelMedium(
                            title,
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.verified_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      AppText.labelSmall(
                        subtitle,
                        color: Colors.white.withValues(alpha: 0.75),
                        maxLines: 1,
                        fontSize: 10,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Icon(
                trailingIcon,
                color: Colors.white.withValues(alpha: 0.8),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DrawerSectionHeader extends StatelessWidget {
  const _DrawerSectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
        ),
        child: AppText.labelSmall(
          title,
          color: AppColors.onSurfaceVariant(context),
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final primary = AppColors.primary(context);
    final onSurface = AppColors.onSurface(context);
    final muted = AppColors.onSurfaceVariant(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.mdValue),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.sm - 2,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.mdValue),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: isSelected ? primary : muted),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: AppText.bodyMedium(
                    label,
                    color: isSelected ? primary : onSurface,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: primary,
                      shape: BoxShape.circle,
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

class _DrawerFooter extends StatelessWidget {
  const _DrawerFooter();

  @override
  Widget build(BuildContext context) {
    final muted = AppColors.onSurfaceVariant(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        border: Border(
          top: BorderSide(
            color: AppColors.outline(context).withValues(alpha: 0.5),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AppText.labelSmall('VEDX v1.0.0', color: muted),
          InkWell(
            onTap: () {
              NavigationUtils.pop(context);
              Get.toNamed(AppRoutes.common.userSettings);
            },
            borderRadius: BorderRadius.circular(AppRadius.smValue),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.xxs,
              ),
              child: Row(
                children: [
                  Icon(Icons.help_outline_rounded, size: 16, color: muted),
                  const SizedBox(width: 4),
                  AppText.labelSmall('Help & Support', color: muted),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
