import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/features/theme/presentation/controllers/theme_controller.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account_settings_page.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/components/toggle.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppAppBar(
        title: 'Settings',
        subtitle: 'Manage account, security & app preferences',
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            const SizedBox(height: 12),
            _buildMenuSection(context),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 8),
            _buildAppPreferencesSection(context),
            const SizedBox(height: 24),
            _buildFooter(context),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // ================= MENU SECTION =================

  Widget _buildMenuSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          _buildWhatsAppTile(
            context,
            icon: Icons.key_outlined,
            iconColor: Colors.teal,
            title: 'Account',
            subtitle: 'Change username, privacy, password',
            onTap: () => Get.to(() => const AccountSettingsPage()),
          ),
          _buildWhatsAppTile(
            context,
            icon: Icons.shield_outlined,
            iconColor: Colors.orange,
            title: 'My Permissions',
            subtitle: 'View your current access & scopes',
            onTap: () => Get.toNamed(
              AppRoutes.common.myPermissions,
              arguments: {'userId': AuthStorage.activeUserId},
            ),
          ),
          _buildWhatsAppTile(
            context,
            icon: Icons.people_outline_rounded,
            iconColor: Colors.purple,
            title: 'Linked Accounts',
            subtitle: 'Switch or link another account',
            onTap: () => Get.toNamed(AppRoutes.common.accounts),
          ),
          _buildWhatsAppTile(
            context,
            icon: Icons.devices_outlined,
            iconColor: Colors.deepPurple,
            title: 'Devices & Sessions',
            subtitle: 'Manage currently logged-in devices',
            onTap: () => Get.toNamed(AppRoutes.auth.sessions),
          ),
        ],
      ),
    );
  }

  Widget _buildWhatsAppTile(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 8.0,
        vertical: 4.0,
      ),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: iconColor, size: 24),
      ),
      title: AppText.bodyMedium(title, fontWeight: FontWeight.w600),
      subtitle: AppText.labelSmall(
        subtitle,
        color: AppColors.onSurfaceVariant(context),
      ),
      trailing: Icon(
        Icons.chevron_right,
        color: AppColors.onSurfaceVariant(context).withValues(alpha: 0.5),
        size: 20,
      ),
      onTap: onTap,
    );
  }

  // ================= PREFERENCES SECTION =================

  Widget _buildAppPreferencesSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
            child: AppText.labelLarge(
              'App Settings',
              fontWeight: FontWeight.bold,
              color: AppColors.primary(context),
            ),
          ),
          AppToggle(
            label: 'Dark Mode',
            value: ThemeController.instance.isDarkMode,
            onChanged: (val) {
              ThemeController.instance.toggleDarkMode();
            },
          ),
          AppToggle(label: "Notifications", value: true, onChanged: (_) {}),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 8.0),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.language,
                color: AppColors.onSurface(context),
                size: 22,
              ),
            ),
            title: const AppText.bodyMedium(
              'Language',
              fontWeight: FontWeight.w500,
            ),
            trailing: AppText.labelLarge(
              'English',
              color: AppColors.onSurfaceVariant(context),
            ),
          ),
        ],
      ),
    );
  }

  // ================= FOOTER =================

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        AppText.labelSmall(
          'Powered By',
          color: AppColors.disabledForeground(context),
        ),
        const SizedBox(height: 2),
        AppText.bodySmall(
          'VEDX Platform',
          fontWeight: FontWeight.bold,
          color: AppColors.onSurfaceVariant(context),
        ),
        const SizedBox(height: 4),
        AppText.labelSmall(
          'Version 1.0.0',
          color: AppColors.disabledForeground(context),
        ),
      ],
    );
  }
}
