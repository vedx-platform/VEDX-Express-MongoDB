import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/spacing.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/auth/data/models/session_model.dart';
import 'package:vedx_frontend/features/auth/presentation/sessions/devices_sessions_controller.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/chip.dart';
import 'package:vedx_frontend/shared/components/dialog.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/utils/date_utils.dart';
import 'package:vedx_frontend/shared/widgets/app_state_view.dart';

class DevicesSessionsPage extends GetView<DevicesSessionsController> {
  const DevicesSessionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        if (controller.isLoading.value && controller.sessions.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.sessions.isEmpty) {
          return CustomScrollView(
            slivers: [
              AppAppBar(
                title: 'Active Sessions',
                subtitle: 'Manage and revoke active device sessions',
                illustration: Icon(
                  Icons.devices_other_rounded,
                  size: 70,
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(context),
              ),
            ],
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchSessions,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              AppAppBar(
                isSliver: true,
                title: 'Active Sessions',
                subtitle: 'Manage and revoke active device sessions',
                illustration: Icon(
                  Icons.devices_other_rounded,
                  size: 70,
                  color: Colors.white.withValues(alpha: 0.24),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.all(AppSpacing.md),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    if (index == 0) return _buildHeader(context);
                    return _buildSessionCard(
                      context,
                      controller.sessions[index - 1],
                    );
                  }, childCount: controller.sessions.length + 1),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final sessionCount = controller.sessions.length;
    return Padding(
      padding: EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const AppText.headlineLarge('Your Devices'),
              AppChip(
                label: '$sessionCount active',
                variant: AppChipVariant.soft,
                color: AppColors.primary(context),
                size: AppChipSize.medium,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.xs),
          const AppText.bodySmall(
            'These are the devices currently logged in to your account. '
            'Revoke any session you don\'t recognize.',
          ),
          SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }

  Widget _buildSessionCard(BuildContext context, SessionModel session) {
    final isRevoking = controller.revokingId.value == session.id;
    final currentDeviceId = AuthStorage.deviceId;
    final isCurrent =
        currentDeviceId != null && session.deviceId == currentDeviceId;
    final timeAgo = session.createdAt != null
        ? _timeAgo(session.createdAt!)
        : 'Unknown';

    final exactDate = session.createdAt != null
        ? AppDateUtils.formatWithTime(session.createdAt!)
        : null;

    final orgName = session.organization?.name;
    final campusName = session.campus?.name;
    final roleName = session.role?.name;
    final ipAddress = session.ipAddress;
    final userName = session.user?.name ?? session.user?.username;

    return AppCard(
      margin: EdgeInsets.only(bottom: AppSpacing.md),
      border: isCurrent
          ? Border.all(color: AppColors.success(context), width: 1.5)
          : null,
      leading: Icon(
        _deviceIcon(session.deviceName),
        color: isCurrent
            ? AppColors.success(context)
            : AppColors.primary(context),
        size: 24,
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.titleMedium(session.deviceName, fontWeight: FontWeight.bold),
          if (isCurrent)
            AppChip(
              label: 'This Device',
              variant: AppChipVariant.soft,
              color: AppColors.success(context),
              size: AppChipSize.small,
            ),
        ],
      ),
      trailing: isRevoking
          ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.error(context),
              ),
            )
          : AppButton(
              onPressed: () => _confirmRevoke(context, session),
              label: 'Logout',
              tooltip: isCurrent
                  ? 'Log out from this device'
                  : 'Revoke session',
              size: AppButtonSize.small,
              variant: AppButtonVariant.outlined,
              color: AppColors.error(context),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Tags section (User, Org, Campus, Role)
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (userName != null && userName.isNotEmpty)
                AppChip(
                  label: userName,
                  leading: Icons.person_outline_rounded,
                  size: AppChipSize.small,
                ),
              if (orgName != null && orgName.isNotEmpty)
                AppChip(
                  label: orgName,
                  leading: Icons.business_outlined,
                  size: AppChipSize.small,
                ),
              if (campusName != null && campusName.isNotEmpty)
                AppChip(
                  label: campusName,
                  leading: Icons.location_on_outlined,
                  size: AppChipSize.small,
                ),
              if (roleName != null && roleName.isNotEmpty)
                AppChip(
                  label: roleName,
                  leading: Icons.shield_outlined,
                  size: AppChipSize.small,
                ),
            ],
          ),

          if (userName != null ||
              orgName != null ||
              campusName != null ||
              roleName != null)
            SizedBox(height: AppSpacing.md),

          // 2. Technical details section (IP and exact time)
          Row(
            children: [
              Icon(
                Icons.dns_outlined,
                size: 14,
                color: AppColors.onSurfaceVariant(
                  context,
                ).withValues(alpha: 0.6),
              ),
              const SizedBox(width: 4),
              AppText.labelMedium(
                ipAddress != null && ipAddress.isNotEmpty
                    ? 'IP: $ipAddress'
                    : 'IP: Unknown',
                color: AppColors.onSurfaceVariant(context),
              ),
              const Spacer(),
              Icon(
                Icons.schedule_rounded,
                size: 14,
                color: AppColors.onSurfaceVariant(
                  context,
                ).withValues(alpha: 0.6),
              ),
              const SizedBox(width: 4),
              AppText.labelMedium(
                'Logged in: $timeAgo',
                color: AppColors.onSurfaceVariant(context),
              ),
            ],
          ),

          if (exactDate != null) ...[
            SizedBox(height: AppSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.date_range_rounded,
                  size: 14,
                  color: AppColors.onSurfaceVariant(
                    context,
                  ).withValues(alpha: 0.6),
                ),
                const SizedBox(width: 4),
                AppText.labelSmall(
                  'Created: $exactDate',
                  color: AppColors.onSurfaceVariant(
                    context,
                  ).withValues(alpha: 0.8),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return const AppStateView(
      type: AppStateViewType.noData,
      title: 'No active sessions found',
      subtitle:
          'There are currently no active device sessions logged into your account.',
    );
  }

  void _confirmRevoke(BuildContext context, SessionModel session) async {
    final currentDeviceId = AuthStorage.deviceId;
    final isCurrent =
        currentDeviceId != null && session.deviceId == currentDeviceId;
    final confirmed = await AppDialog.showDelete(
      context: context,
      title: isCurrent ? 'Log Out' : 'Revoke Session',
      content: isCurrent
          ? 'Are you sure you want to log out and revoke the session on this device?'
          : 'Are you sure you want to revoke the session on "${session.deviceName}"?',
      confirmText: isCurrent ? 'Log Out' : 'Revoke',
    );
    if (confirmed == true) {
      controller.revokeSession(session.id);
    }
  }

  IconData _deviceIcon(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('iphone') || lower.contains('ipad')) {
      return Icons.phone_iphone_rounded;
    }
    if (lower.contains('samsung') ||
        lower.contains('pixel') ||
        lower.contains('oneplus') ||
        lower.contains('xiaomi') ||
        lower.contains('android')) {
      return Icons.phone_android_rounded;
    }
    if (lower.contains('web') || lower.contains('chrome')) {
      return Icons.language_rounded;
    }
    if (lower.contains('desktop') || lower.contains('windows')) {
      return Icons.desktop_windows_rounded;
    }
    return Icons.devices_rounded;
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
