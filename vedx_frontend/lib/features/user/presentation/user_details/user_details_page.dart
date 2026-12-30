import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/gradients.dart';
import 'package:vedx_frontend/app/theme/tokens/radius.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/features/user/data/enums/allergy_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/gender.dart';
import 'package:vedx_frontend/features/user/data/enums/score_type_enum.dart';
import 'package:vedx_frontend/features/user/data/enums/user_status.dart';
import 'package:vedx_frontend/features/user/data/models/address_model.dart';
import 'package:vedx_frontend/features/user/data/models/user_education_model.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_controller.dart';
import 'package:vedx_frontend/shared/components/avatar.dart';
import 'package:vedx_frontend/shared/components/bottom_sheet.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/snack_bar.dart';
import 'package:vedx_frontend/shared/components/tab_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/navigation_utils.dart';
import 'package:vedx_frontend/shared/utils/url_launcher_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';
import 'package:vedx_frontend/shared/widgets/info_tile.dart';
import 'package:vedx_frontend/shared/widgets/pattern_background.dart';

class UserDetailsPage extends GetView<UserDetailsController> {
  const UserDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.publicProfile == null &&
            controller.fullProfile == null) {
          return const Center(
            child: AppStateView(
              type: AppStateViewType.noData,
              title: 'Profile not found',
              subtitle: 'The requested user profile could not be found.',
            ),
          );
        }

        return _buildScrollableContent(context);
      }),
    );
  }

  Widget _buildScrollableContent(BuildContext context) {
    final bool showPrivatePlaceholder =
        controller.isPrivate && !controller.isCurrentUser;

    if (showPrivatePlaceholder) {
      return RefreshIndicator(
        onRefresh: () => controller.loadUserDetails(controller.userId),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _ProfileHeader(
                onOptionsPressed: () => _showOptionsBottomSheet(context),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: const AppStateView(
                  type: AppStateViewType.noPermission,
                  title: 'This Account is Private',
                  subtitle:
                      'Follow this profile to see their details and achievements.',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final double statusBarHeight = MediaQuery.of(context).padding.top;

    return DefaultTabController(
      length: 3,
      child: RefreshIndicator(
        onRefresh: () => controller.loadUserDetails(controller.userId),
        child: NestedScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverToBoxAdapter(
                child: _ProfileHeader(
                  onOptionsPressed: () => _showOptionsBottomSheet(context),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _StickyTabBarDelegate(
                  statusBarHeight: statusBarHeight,
                  child: _buildProfileTabBar(context),
                ),
              ),
            ];
          },
          body: const TabBarView(
            children: [
              _AboutTabContent(),
              SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.all(AppSpacing.lg),
                child: AppStateView(
                  type: AppStateViewType.noData,
                  title: 'No Posts Yet',
                  subtitle:
                      'When this user shares posts, they will show up here.',
                ),
              ),
              SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.all(AppSpacing.lg),
                child: AppStateView(
                  type: AppStateViewType.noData,
                  title: 'No Achievements Yet',
                  subtitle:
                      'Achievements earned by this user will be displayed here.',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTabBar(BuildContext context) {
    return AppTabBar(
      tabTitles: const ['About', 'Posts', 'Achievements'],
      icons: const [
        Icons.info_outline_rounded,
        Icons.grid_on_rounded,
        Icons.emoji_events_outlined,
      ],
    );
  }

  void _showOptionsBottomSheet(BuildContext context) {
    final status = controller.status;
    final List<Map<String, dynamic>> options = [];

    if (status == UserStatus.active) {
      options.addAll([
        {
          'id': 'suspend',
          'title': 'Suspend User',
          'description': 'Temporarily disable user access and operations',
          'icon': Icons.pause_circle_outline,
          'color': null,
          'onTap': () => controller.suspend(context, 'Admin action', '7d'),
        },
        {
          'id': 'block',
          'title': 'Block User',
          'description': 'Restrict user access permanently',
          'icon': Icons.block,
          'color': null,
          'onTap': () => controller.block(context, 'Admin action'),
        },
        {
          'id': 'delete',
          'title': 'Delete User',
          'description': 'Delete user profile (soft-delete)',
          'icon': Icons.delete_outline,
          'color': AppColors.error(context),
          'onTap': () => controller.deleteUser(context),
        },
      ]);
    } else if (status == UserStatus.suspended) {
      options.addAll([
        {
          'id': 'activate',
          'title': 'Activate User',
          'description': 'Enable user profile and restore access',
          'icon': Icons.play_circle_outline,
          'color': null,
          'onTap': () => controller.activate(context),
        },
        {
          'id': 'block',
          'title': 'Block User',
          'description': 'Restrict user access permanently',
          'icon': Icons.block,
          'color': null,
          'onTap': () => controller.block(context, 'Admin action'),
        },
        {
          'id': 'delete',
          'title': 'Delete User',
          'description': 'Delete user profile (soft-delete)',
          'icon': Icons.delete_outline,
          'color': AppColors.error(context),
          'onTap': () => controller.deleteUser(context),
        },
      ]);
    } else if (status == UserStatus.blocked) {
      options.addAll([
        {
          'id': 'unblock',
          'title': 'Unblock User',
          'description': 'Allow user access again',
          'icon': Icons.lock_open,
          'color': null,
          'onTap': () => controller.unblock(context),
        },
        {
          'id': 'delete',
          'title': 'Delete User',
          'description': 'Delete user profile (soft-delete)',
          'icon': Icons.delete_outline,
          'color': AppColors.error(context),
          'onTap': () => controller.deleteUser(context),
        },
      ]);
    } else if (status == UserStatus.deleted) {
      options.addAll([
        {
          'id': 'restore',
          'title': 'Restore User',
          'description': 'Restore soft-deleted user profile',
          'icon': Icons.restore,
          'color': null,
          'onTap': () => controller.restore(context),
        },
      ]);
    }

    AppBottomSheet.show(
      context: context,
      title: 'Account Actions',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...options.map(
            (opt) => ListTile(
              leading: Icon(
                opt['icon'] as IconData,
                color: opt['color'] as Color? ?? AppColors.onSurface(context),
              ),
              title: AppText.bodyMedium(
                opt['title'] as String,
                fontWeight: FontWeight.w600,
                color: opt['color'] as Color?,
              ),
              subtitle: AppText.labelSmall(
                opt['description'] as String,
                color: opt['color'] == null
                    ? AppColors.onSurfaceVariant(context)
                    : (opt['color'] as Color).withValues(alpha: 0.7),
              ),
              onTap: () {
                Navigator.of(context).pop();
                (opt['onTap'] as VoidCallback)();
              },
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderActionButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }
}

class _ProfileHeader extends GetView<UserDetailsController> {
  final VoidCallback onOptionsPressed;

  const _ProfileHeader({required this.onOptionsPressed});

  @override
  Widget build(BuildContext context) {
    final double statusBarHeight = MediaQuery.of(context).padding.top;
    final double coverHeight = statusBarHeight + kToolbarHeight + 90;

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Column(
          children: [
            // ── Cover Photo Header ──
            Container(
              height: coverHeight,
              width: double.infinity,
              decoration: BoxDecoration(gradient: AppGradients.cosmicPop),
              // color: AppColors.primary(context),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Abstract pattern background overlay
                  Positioned.fill(
                    child: AppPatternBackground(
                      pattern: PatternType.circuitBoard,
                      color: Colors.white.withValues(alpha: 0.2),
                      child: const SizedBox.expand(),
                    ),
                  ),

                  // Bottom subtle gradient transition
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 50,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.1),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Header Top Bar Actions
                  Positioned(
                    top: statusBarHeight + AppSpacing.sm,
                    left: AppSpacing.md,
                    child: _HeaderActionButton(
                      icon: Icons.arrow_back_rounded,
                      onTap: () => NavigationUtils.pop(context),
                    ),
                  ),
                  Positioned(
                    top: statusBarHeight + AppSpacing.sm,
                    right: AppSpacing.md,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _HeaderActionButton(
                          icon: Icons.share_rounded,
                          onTap: () => AppSnackBar.showInfo(
                            "Profile sharing coming soon",
                          ),
                        ),
                        if (controller.isCurrentUser) ...[
                          const SizedBox(width: AppSpacing.xs),
                          _HeaderActionButton(
                            icon: Icons.edit_note_rounded,
                            onTap: () =>
                                Get.toNamed(
                                  AppRoutes.user.editBasicInfo(
                                    controller.userId,
                                  ),
                                )?.then(
                                  (_) => controller.loadUserDetails(
                                    controller.userId,
                                  ),
                                ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          _HeaderActionButton(
                            icon: Icons.settings_rounded,
                            onTap: () =>
                                Get.toNamed(AppRoutes.common.userSettings),
                          ),
                        ],
                        const SizedBox(width: AppSpacing.xs),
                        Obx(() {
                          if (controller.isLoading.value ||
                              controller.status == null) {
                            return const SizedBox.shrink();
                          }
                          return _HeaderActionButton(
                            icon: Icons.more_vert_rounded,
                            onTap: onOptionsPressed,
                          );
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Main Profile Details Card ──
            Container(
              color: AppColors.surface(context),
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                left: AppSpacing.md,
                right: AppSpacing.md,
                bottom: AppSpacing.md,
              ),
              child: Column(
                children: [
                  // Full Name & Verified Icon
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: AppText.headlineSmall(
                          controller.name,
                          fontWeight: FontWeight.w800,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      if (controller.isVerified) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.verified,
                          color: AppColors.primary(context),
                          size: 20,
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 4),

                  // Username Handle & Meta Info
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: () {
                          Clipboard.setData(
                            ClipboardData(text: '@${controller.userHandle}'),
                          );
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          child: Row(
                            children: [
                              AppText.bodyMedium(
                                '@${controller.userHandle}',
                                color: AppColors.primary(context),
                                fontWeight: FontWeight.w600,
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.copy_rounded,
                                size: 13,
                                color: AppColors.primary(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (controller.isPrivate) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.onSurfaceVariant(
                              context,
                            ).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lock_outline_rounded,
                                color: AppColors.onSurfaceVariant(context),
                                size: 12,
                              ),
                              const SizedBox(width: 3),
                              AppText.labelSmall(
                                "Private",
                                color: AppColors.onSurfaceVariant(context),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (controller.gender != null) ...[
                        const SizedBox(width: 6),
                        Icon(
                          controller.gender!.icon,
                          color: controller.gender == Gender.male
                              ? Colors.blue
                              : controller.gender == Gender.female
                              ? Colors.pink
                              : AppColors.onSurfaceVariant(context),
                          size: 16,
                        ),
                      ],
                    ],
                  ),

                  if (controller.status != null &&
                      controller.status != UserStatus.active) ...[
                    const SizedBox(height: AppSpacing.xs),
                    AppChip(
                      label: controller.status!.label,
                      color: controller.status!.color,
                      isPill: true,
                    ),
                  ],

                  // Bio container
                  if (controller.bio.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow(context),
                        borderRadius: AppRadius.md,
                      ),
                      child: AppText.bodyMedium(
                        controller.bio,
                        color: AppColors.onSurface(context),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],

                  const SizedBox(height: AppSpacing.md),

                  // Quick Stats Metric Bar
                  _buildQuickStatsRow(context),

                  const SizedBox(height: AppSpacing.md),

                  // Action Buttons
                  if (!controller.isCurrentUser)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: AppButton(
                            label: "Follow",
                            icon: Icons.person_add_rounded,
                            variant: AppButtonVariant.filled,
                            size: AppButtonSize.medium,
                            onPressed: () => AppSnackBar.showInfo(
                              "Follow feature coming soon",
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: AppButton(
                            label: "Message",
                            icon: Icons.chat_bubble_outline_rounded,
                            variant: AppButtonVariant.outlined,
                            size: AppButtonSize.medium,
                            onPressed: () => AppSnackBar.showInfo(
                              "Messaging feature coming soon",
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: AppButton(
                            label: "Edit Profile",
                            icon: Icons.edit_rounded,
                            variant: AppButtonVariant.filled,
                            size: AppButtonSize.medium,
                            onPressed: () =>
                                Get.toNamed(
                                  AppRoutes.user.editBasicInfo(
                                    controller.userId,
                                  ),
                                )?.then(
                                  (_) => controller.loadUserDetails(
                                    controller.userId,
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        AppButton(
                          icon: Icons.tune_rounded,
                          variant: AppButtonVariant.outlined,
                          size: AppButtonSize.medium,
                          tooltip: 'Account Settings',
                          onPressed: () =>
                              Get.toNamed(AppRoutes.common.userSettings),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),

        // ── Floating Avatar Layer ──
        Positioned(
          top: coverHeight - 50,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.surface(context), width: 4),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Obx(() {
              return AppAvatar(
                source: controller.avatar,
                fallback: controller.name.isNotEmpty ? controller.name : '?',
                size: AppAvatarSize.xxl,
                enableFullScreen: true,
                isLoading: controller.isAvatarUploading.value,
                actionIcon: controller.isCurrentUser
                    ? Icons.camera_alt_rounded
                    : null,
                onActionTap: () => _showAvatarOptions(context),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatsRow(BuildContext context) {
    final educationCount = controller.education?.length ?? 0;
    final skillsCount = controller.skills?.length ?? 0;
    final isVerified = controller.isVerified;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.md,
        border: Border.all(
          color: AppColors.outline(context).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            icon: Icons.school_outlined,
            value: educationCount > 0 ? '$educationCount' : '0',
            label: 'Education',
          ),
          Container(
            height: 24,
            width: 1,
            color: AppColors.outline(context).withValues(alpha: 0.3),
          ),
          _buildStatItem(
            context,
            icon: Icons.psychology_outlined,
            value: skillsCount > 0 ? '$skillsCount' : '0',
            label: 'Skills',
          ),
          Container(
            height: 24,
            width: 1,
            color: AppColors.outline(context).withValues(alpha: 0.3),
          ),
          _buildStatItem(
            context,
            icon: isVerified
                ? Icons.verified_user_rounded
                : Icons.shield_outlined,
            value: isVerified ? 'Verified' : 'Member',
            label: 'Status',
            valueColor: isVerified ? AppColors.primary(context) : null,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    Color? valueColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: valueColor ?? AppColors.primary(context),
            ),
            const SizedBox(width: 4),
            AppText.titleSmall(
              value,
              fontWeight: FontWeight.bold,
              color: valueColor ?? AppColors.onSurface(context),
            ),
          ],
        ),
        const SizedBox(height: 2),
        AppText.labelSmall(
          label,
          color: AppColors.onSurfaceVariant(context),
          fontSize: 10,
        ),
      ],
    );
  }

  void _showAvatarOptions(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      title: 'Profile Photo',
      showCloseButton: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: Icon(
              Icons.photo_library_outlined,
              color: AppColors.onSurface(context),
            ),
            title: const AppText.bodyMedium(
              'Upload Photo',
              fontWeight: FontWeight.w600,
            ),
            onTap: () {
              NavigationUtils.pop(context);
              controller.pickAndUploadAvatar();
            },
          ),
          if (controller.avatar != null && controller.avatar!.isNotEmpty)
            ListTile(
              leading: Icon(
                Icons.delete_outline_rounded,
                color: AppColors.error(context),
              ),
              title: AppText.bodyMedium(
                'Remove Photo',
                fontWeight: FontWeight.w600,
                color: AppColors.error(context),
              ),
              onTap: () {
                NavigationUtils.pop(context);
                controller.removeAvatar();
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _AboutTabContent extends GetView<UserDetailsController> {
  const _AboutTabContent();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        children: [
          if (controller.isFullProfile) ...[
            const _BasicInfoCard(),
            const SizedBox(height: AppSpacing.md),
            const _PersonalProfileCard(),
            const SizedBox(height: AppSpacing.md),
            const _AddressSection(),
            const SizedBox(height: AppSpacing.md),
            const _FamilySection(),
            const SizedBox(height: AppSpacing.md),
            const _EmergencySection(),
            const SizedBox(height: AppSpacing.md),
            const _EducationSection(),
            const SizedBox(height: AppSpacing.md),
            const _SkillsSection(),
            const SizedBox(height: AppSpacing.md),
            const _MetaCard(),
          ],
        ],
      ),
    );
  }
}

class _BasicInfoCard extends GetView<UserDetailsController> {
  const _BasicInfoCard();

  @override
  Widget build(BuildContext context) {
    final user = controller.fullProfile;
    final pub = controller.publicProfile;
    final name = user?.name ?? pub?.name ?? '';
    final username = user?.username ?? pub?.username ?? '';
    final genderLabel = controller.gender?.label ?? 'Not specified';
    final dobVal = user?.dob != null
        ? DateFormat('dd MMMM yyyy').format(user!.dob!)
        : 'Not specified';
    final ageVal = user?.age != null ? "${user!.age} years" : 'Not specified';
    final bioVal = user?.bio.isNotEmpty == true ? user!.bio : 'No bio added';

    return AppCard(
      title: 'Basic Info',
      leading: Icons.person_outline,
      trailing: controller.isCurrentUser
          ? AppButton(
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.icon,
              size: AppButtonSize.medium,
              tooltip: 'Edit Basic Info',
              onPressed: () => Get.toNamed(
                AppRoutes.user.editBasicInfo(controller.userId),
              )?.then((_) => controller.loadUserDetails(controller.userId)),
            )
          : null,
      child: Column(
        children: [
          AppInfoTile(
            leading: Icons.badge_outlined,
            label: 'Full Name',
            value: name,
          ),
          AppInfoTile(
            leading: Icons.alternate_email,
            label: 'Username',
            value: '@$username',
            showCopyButton: true,
          ),
          AppInfoTile(
            leading: Icons.wc_outlined,
            label: 'Gender',
            value: genderLabel,
          ),
          AppInfoTile(
            leading: Icons.cake_outlined,
            label: 'Date of Birth',
            value: dobVal,
          ),
          if (user?.age != null)
            AppInfoTile(
              leading: Icons.calendar_today_outlined,
              label: 'Age',
              value: ageVal,
            ),
          AppInfoTile(
            leading: Icons.notes_outlined,
            label: 'Bio',
            value: bioVal,
          ),
        ],
      ),
    );
  }
}

class _PersonalProfileCard extends GetView<UserDetailsController> {
  const _PersonalProfileCard();

  @override
  Widget build(BuildContext context) {
    final user = controller.fullProfile;
    final phone = user?.phone ?? 'Not set';
    final email = user?.email ?? 'Not linked';
    final personal = user?.personal;

    final tiles = <Widget>[];

    if (personal != null) {
      if (personal.bloodGroup != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.bloodtype_outlined,
            label: 'Blood Group',
            value: personal.bloodGroup!.label,
          ),
        );
      }
      if (personal.maritalStatus != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.favorite_border_outlined,
            label: 'Marital Status',
            value: personal.maritalStatus!.label,
          ),
        );
      }
      if (personal.religion != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.church_outlined,
            label: 'Religion',
            value: personal.religion!,
          ),
        );
      }
      if (personal.category != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.category_outlined,
            label: 'Category',
            value: personal.category!.label,
          ),
        );
      }
      if (personal.nationality != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.flag_outlined,
            label: 'Nationality',
            value: personal.nationality!.label,
          ),
        );
      }
      tiles.add(
        AppInfoTile(
          leading: Icons.healing_outlined,
          label: 'Disability',
          value: personal.disability == true ? 'Yes' : 'No',
        ),
      );
      if (personal.height != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.height_outlined,
            label: 'Height',
            value: '${personal.height} cm',
          ),
        );
      }
      if (personal.weight != null) {
        tiles.add(
          AppInfoTile(
            leading: Icons.monitor_weight_outlined,
            label: 'Weight',
            value: '${personal.weight} kg',
          ),
        );
      }
      if (personal.allergies != null && personal.allergies!.isNotEmpty) {
        tiles.add(
          AppInfoTile(
            leading: Icons.warning_amber_rounded,
            label: 'Allergies',
            value: personal.allergies!.map((Allergy e) => e.label).join(', '),
          ),
        );
      }
      if (personal.languages != null && personal.languages!.isNotEmpty) {
        tiles.add(
          AppInfoTile(
            leading: Icons.translate_rounded,
            label: 'Languages Known',
            value: personal.languages!.map((l) => l.label).join(', '),
          ),
        );
      }
    }

    tiles.add(
      AppInfoTile(
        leading: Icons.phone,
        label: 'Phone Number',
        value: phone,
        showCopyButton: phone != 'Not set',
        showPhoneButton: phone != 'Not set',
      ),
    );
    tiles.add(
      AppInfoTile(
        leading: Icons.email,
        label: 'Email Address',
        value: email,
        showCopyButton: email != 'Not linked',
        showEmailButton: email != 'Not linked',
      ),
    );

    return AppCard(
      title: 'Personal Info',
      leading: Icons.badge_outlined,
      trailing: controller.isCurrentUser
          ? AppButton(
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.icon,
              size: AppButtonSize.medium,
              tooltip: 'Edit Personal Info',
              onPressed: () => Get.toNamed(
                AppRoutes.user.editPersonal(controller.userId),
              )?.then((_) => controller.loadUserDetails(controller.userId)),
            )
          : null,
      child: Column(children: tiles),
    );
  }
}

class _AddressSection extends GetView<UserDetailsController> {
  const _AddressSection();

  @override
  Widget build(BuildContext context) {
    final addr = controller.fullProfile?.address;
    final curr = addr?.current;
    final perm = addr?.permanent;

    return AppCard(
      title: 'Addresses',
      leading: Icons.home_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAddressCard(
            context,
            title: 'Current',
            icon: Icons.my_location_outlined,
            address: curr,
            onEdit: controller.isCurrentUser
                ? () => Get.toNamed(
                    AppRoutes.user.editCurrentAddress(controller.userId),
                  )?.then((_) => controller.loadUserDetails(controller.userId))
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildAddressCard(
            context,
            title: 'Permanent',
            icon: Icons.home_work_outlined,
            address: perm,
            onEdit: controller.isCurrentUser
                ? () => Get.toNamed(
                    AppRoutes.user.editPermanentAddress(controller.userId),
                  )?.then((_) => controller.loadUserDetails(controller.userId))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required AddressModel? address,
    VoidCallback? onEdit,
  }) {
    final parts = <String>[];
    if (address != null) {
      if (address.line != null && address.line!.isNotEmpty) {
        parts.add(address.line!);
      }
      if (address.landmark != null && address.landmark!.isNotEmpty) {
        parts.add("Landmark: ${address.landmark!}");
      }
      if (address.city != null && address.city!.isNotEmpty) {
        parts.add(address.city!);
      }
      if (address.district != null) {
        parts.add(address.district!.label);
      }
      if (address.state != null) {
        parts.add(address.state!.label);
      }
      if (address.country != null) {
        parts.add(address.country!.label);
      }
      if (address.pincode != null && address.pincode!.isNotEmpty) {
        parts.add("Pincode: ${address.pincode!}");
      }
    }

    final fullAddress = parts.join(", ");

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.md,
        border: Border.all(
          color: AppColors.outline(context).withValues(alpha: 0.38),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary(context), size: 20),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: AppText.titleMedium(title, fontWeight: FontWeight.bold),
              ),
              if (fullAddress.isNotEmpty) ...[
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: fullAddress));
                    AppSnackBar.showSuccess("$title copied");
                  },
                  child: Icon(
                    Icons.copy_rounded,
                    size: 18,
                    color: AppColors.onSurfaceVariant(context),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                GestureDetector(
                  onTap: () => UrlLauncherUtils.launchMapsAddress(fullAddress),
                  child: Icon(
                    Icons.map_outlined,
                    size: 18,
                    color: AppColors.primary(context),
                  ),
                ),
              ],
              if (onEdit != null) ...[
                const SizedBox(width: AppSpacing.sm),
                AppButton(
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.icon,
                  size: AppButtonSize.medium,
                  tooltip: 'Edit $title Address',
                  onPressed: onEdit,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          AppText.bodySmall(
            fullAddress.isNotEmpty ? fullAddress : 'No details provided',
            color: AppColors.onSurfaceVariant(context),
          ),
        ],
      ),
    );
  }
}

class _FamilySection extends GetView<UserDetailsController> {
  const _FamilySection();

  @override
  Widget build(BuildContext context) {
    final family = controller.fullProfile?.family;
    final father = family?.father;
    final mother = family?.mother;

    return AppCard(
      title: 'Family',
      leading: Icons.family_restroom_outlined,
      child: Column(
        children: [
          _buildMemberCard(
            context,
            title: 'Father',
            icon: Icons.male_rounded,
            iconColor: Colors.blue,
            member: father,
            onEdit: controller.isCurrentUser
                ? () => Get.toNamed(
                    AppRoutes.user.editFather(controller.userId),
                  )?.then((_) => controller.loadUserDetails(controller.userId))
                : null,
          ),
          const SizedBox(height: AppSpacing.md),
          _buildMemberCard(
            context,
            title: 'Mother',
            icon: Icons.female_rounded,
            iconColor: Colors.pink,
            member: mother,
            onEdit: controller.isCurrentUser
                ? () => Get.toNamed(
                    AppRoutes.user.editMother(controller.userId),
                  )?.then((_) => controller.loadUserDetails(controller.userId))
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color iconColor,
    required dynamic member,
    VoidCallback? onEdit,
  }) {
    final name = member?.name ?? 'Not set';
    final phone = member?.phone;
    final qual = member?.qualification?.label;
    final occ = member?.occupation?.label;
    final inc = member?.income?.label;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow(context),
        borderRadius: AppRadius.md,
        border: Border.all(
          color: AppColors.outline(context).withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: AppText.titleMedium(title, fontWeight: FontWeight.bold),
              ),
              if (onEdit != null)
                AppButton(
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.icon,
                  size: AppButtonSize.medium,
                  tooltip: 'Edit $title Details',
                  onPressed: onEdit,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          AppInfoTile(
            leading: Icons.person_outline,
            label: 'Full Name',
            value: name,
          ),
          if (phone != null && phone.isNotEmpty) ...[
            AppInfoTile(
              leading: Icons.phone_outlined,
              label: 'Phone Number',
              value: phone,
              showCopyButton: true,
              showPhoneButton: true,
            ),
          ],
          if (qual != null) ...[
            AppInfoTile(
              leading: Icons.school_outlined,
              label: 'Qualification',
              value: qual,
            ),
          ],
          if (occ != null) ...[
            AppInfoTile(
              leading: Icons.work_outline,
              label: 'Occupation',
              value: occ,
            ),
          ],
          if (inc != null) ...[
            AppInfoTile(
              leading: Icons.attach_money_outlined,
              label: 'Annual Income',
              value: inc,
            ),
          ],
        ],
      ),
    );
  }
}

class _EmergencySection extends GetView<UserDetailsController> {
  const _EmergencySection();

  @override
  Widget build(BuildContext context) {
    final emergency = controller.fullProfile?.emergency;
    final name = emergency?.name ?? 'Not specified';
    final relation = emergency?.relation?.label ?? 'Not specified';
    final phone = emergency?.phone ?? 'Not set';
    final altPhone = emergency?.alternatePhone;

    return AppCard(
      title: 'Emergency Contact',
      leading: Icon(Icons.emergency_outlined, color: AppColors.error(context)),
      color: AppColors.error(context).withValues(alpha: 0.04),
      border: Border.all(
        color: AppColors.error(context).withValues(alpha: 0.2),
        width: 1,
      ),
      trailing: controller.isCurrentUser
          ? AppButton(
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.icon,
              size: AppButtonSize.medium,
              tooltip: 'Edit Emergency Contact',
              onPressed: () => Get.toNamed(
                AppRoutes.user.editEmergency(controller.userId),
              )?.then((_) => controller.loadUserDetails(controller.userId)),
            )
          : null,
      child: Column(
        children: [
          AppInfoTile(
            leading: Icons.contact_emergency_outlined,
            label: 'Contact Person ($relation)',
            value: name,
          ),
          AppInfoTile(
            leading: Icons.phone_outlined,
            label: 'Primary Phone',
            value: phone,
            showCopyButton: phone != 'Not set',
            showPhoneButton: phone != 'Not set',
          ),
          if (altPhone != null && altPhone.isNotEmpty)
            AppInfoTile(
              leading: Icons.phone_iphone_outlined,
              label: 'Alternate Phone',
              value: altPhone,
              showCopyButton: true,
              showPhoneButton: true,
            ),
        ],
      ),
    );
  }
}

class _EducationSection extends GetView<UserDetailsController> {
  const _EducationSection();

  @override
  Widget build(BuildContext context) {
    final education = controller.education;
    final hasEducation = education != null && education.isNotEmpty;

    return AppCard(
      title: 'Education & Qualifications',
      leading: Icons.school_outlined,
      trailing: controller.isCurrentUser
          ? AppButton(
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.icon,
              size: AppButtonSize.medium,
              tooltip: 'Manage Education',
              onPressed: () => Get.toNamed(
                AppRoutes.user.editEducation(controller.userId),
              )?.then((_) => controller.loadUserDetails(controller.userId)),
            )
          : null,
      child: !hasEducation
          ? const AppInfoTile(
              leading: Icons.school_outlined,
              label: 'Education History',
              value: 'No education entries added yet',
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: education.asMap().entries.map((entry) {
                final idx = entry.key;
                final edu = entry.value;
                final isLast = idx == education.length - 1;
                return _buildEducationItem(context, edu, isLast);
              }).toList(),
            ),
    );
  }

  Widget _buildEducationItem(
    BuildContext context,
    UserEducationModel edu,
    bool isLast,
  ) {
    final startStr = DateFormat('MMM yyyy').format(edu.startDate);
    final dateRangeStr = edu.isCurrent
        ? '$startStr - Present'
        : (edu.endDate != null
              ? '$startStr - ${DateFormat('MMM yyyy').format(edu.endDate!)}'
              : startStr);

    final scoreStr =
        (edu.scoreType != ScoreType.none &&
            edu.score != null &&
            edu.score!.isNotEmpty)
        ? '${edu.scoreType.label}: ${edu.score}'
        : null;

    final titleParts = <String>[];
    if (edu.course != null && edu.course!.isNotEmpty) {
      titleParts.add(edu.course!);
    }
    if (edu.specialization != null && edu.specialization!.isNotEmpty) {
      titleParts.add(edu.specialization!);
    }
    final courseTitle = titleParts.isNotEmpty
        ? titleParts.join(' in ')
        : edu.level.label;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary(context).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.school_rounded,
                  color: AppColors.primary(context),
                  size: 16,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: AppColors.primary(context).withValues(alpha: 0.15),
                  ),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              edu.institutionName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface(context),
                              ),
                            ),
                            if (edu.boardOrUniversity != null &&
                                edu.boardOrUniversity!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                edu.boardOrUniversity!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant(context),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppChip(
                        label: edu.level.label,
                        variant: AppChipVariant.soft,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    courseTitle,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.onSurface(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: AppColors.onSurfaceVariant(
                          context,
                        ).withValues(alpha: 0.6),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        dateRangeStr,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant(context),
                        ),
                      ),
                    ],
                  ),
                  if (edu.enrollmentNumber != null &&
                      edu.enrollmentNumber!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 12,
                          color: AppColors.onSurfaceVariant(
                            context,
                          ).withValues(alpha: 0.6),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Roll: ${edu.enrollmentNumber}',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.onSurfaceVariant(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (scoreStr != null || edu.documentId != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (scoreStr != null)
                          AppChip(
                            label: scoreStr,
                            variant: AppChipVariant.soft,
                            color: AppColors.success(context),
                            leading: Icons.grade_rounded,
                          ),
                        if (edu.documentId != null) ...[
                          if (scoreStr != null) const SizedBox(width: 8),
                          AppChip(
                            label: 'Document Uploaded',
                            variant: AppChipVariant.soft,
                            color: AppColors.info(context),
                            size: AppChipSize.small,
                            leading: Icons.assignment_outlined,
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SkillsSection extends GetView<UserDetailsController> {
  const _SkillsSection();

  @override
  Widget build(BuildContext context) {
    final skills = controller.skills;
    final hasSkills = skills != null && skills.isNotEmpty;

    return AppCard(
      title: 'Skills & Expertise',
      leading: Icons.psychology_outlined,
      trailing: controller.isCurrentUser
          ? AppButton(
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.icon,
              size: AppButtonSize.medium,
              tooltip: 'Edit Skills',
              onPressed: () => Get.toNamed(
                AppRoutes.user.editSkills(controller.userId),
              )?.then((_) => controller.loadUserDetails(controller.userId)),
            )
          : null,
      child: !hasSkills
          ? const AppInfoTile(
              leading: Icons.psychology_outlined,
              label: 'Skills',
              value: 'No skills added yet',
            )
          : SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: skills
                    .map(
                      (skill) => AppChip(
                        label: skill,
                        variant: AppChipVariant.soft,
                        leading: Icons.verified_outlined,
                      ),
                    )
                    .toList(),
              ),
            ),
    );
  }
}

class _MetaCard extends GetView<UserDetailsController> {
  const _MetaCard();

  @override
  Widget build(BuildContext context) {
    final user = controller.fullProfile;
    final status = controller.status;
    final createdAt = controller.createdAt;

    final List<Widget> rows = [];
    final List<Widget> tiles = [];

    final aadhaarVal = controller.aadhaar;
    if (aadhaarVal != null && aadhaarVal.isNotEmpty) {
      final isPlainAadhaar = RegExp(r'^\d{12}$').hasMatch(aadhaarVal);
      final displayAadhaar = isPlainAadhaar
          ? 'XXXX XXXX ${aadhaarVal.substring(8)}'
          : (aadhaarVal.length > 10
                ? '${aadhaarVal.substring(0, 4)}...${aadhaarVal.substring(aadhaarVal.length - 4)}'
                : aadhaarVal);

      tiles.add(
        AppInfoTile(
          leading: Icons.fingerprint_outlined,
          label: 'Aadhaar Card',
          value: displayAadhaar,
          margin: EdgeInsets.zero,
          showCopyButton: true,
        ),
      );
    }

    if (status != null) {
      tiles.add(
        AppInfoTile(
          leading: Icons.verified_user_outlined,
          label: 'Account Status',
          value: status.label,
          margin: EdgeInsets.zero,
        ),
      );
    }

    tiles.add(
      AppInfoTile(
        leading: Icons.verified_outlined,
        label: 'Verification Status',
        value: controller.isVerified ? 'Verified' : 'Not Verified',
        margin: EdgeInsets.zero,
      ),
    );

    if (createdAt != null) {
      tiles.add(
        AppInfoTile(
          leading: Icons.person_add_alt_1_outlined,
          label: 'Membership Since',
          value: DateFormat('dd MMM yyyy').format(createdAt),
          margin: EdgeInsets.zero,
        ),
      );
    }

    final createdBy = user?.createdBy;
    if (createdBy != null) {
      tiles.add(
        AppInfoTile(
          leading: Icons.create_new_folder_outlined,
          label: 'Created By',
          value: createdBy.name,
          margin: EdgeInsets.zero,
        ),
      );
    }

    final updatedBy = user?.updatedBy;
    if (updatedBy != null) {
      tiles.add(
        AppInfoTile(
          leading: Icons.update_outlined,
          label: 'Updated By',
          value: updatedBy.name,
          margin: EdgeInsets.zero,
        ),
      );
    }

    for (int i = 0; i < tiles.length; i += 2) {
      if (i + 1 < tiles.length) {
        rows.add(
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? AppSpacing.xl : 0),
            child: Row(
              children: [
                Expanded(child: tiles[i]),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: tiles[i + 1]),
              ],
            ),
          ),
        );
      } else {
        rows.add(
          Padding(
            padding: EdgeInsets.only(top: i > 0 ? AppSpacing.xl : 0),
            child: Row(children: [Expanded(child: tiles[i])]),
          ),
        );
      }
    }

    return AppCard(
      title: 'Account Logs & System Meta',
      leading: Icons.settings_applications_outlined,
      child: Column(
        children: [
          ...rows,
          if (user?.statusReason != null) ...[
            const SizedBox(height: AppSpacing.md),
            AppInfoTile(
              leading: Icons.info_outline,
              label: 'Status Reason',
              value: user?.statusReason ?? '',
              isHorizontal: false,
              margin: EdgeInsets.zero,
            ),
          ],
        ],
      ),
    );
  }
}

class _StickyTabBarDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double statusBarHeight;

  _StickyTabBarDelegate({required this.child, required this.statusBarHeight});

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface(context),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
      ),
      child: Column(
        children: [
          SizedBox(height: statusBarHeight),
          SizedBox(height: 49.0, child: child),
        ],
      ),
    );
  }

  @override
  double get maxExtent => 49.0 + statusBarHeight;

  @override
  double get minExtent => 49.0 + statusBarHeight;

  @override
  bool shouldRebuild(covariant _StickyTabBarDelegate oldDelegate) {
    return oldDelegate.statusBarHeight != statusBarHeight ||
        oldDelegate.child != child;
  }
}
