import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: const AppAppBar(title: 'Account Settings'),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSettingTile(
              context,
              icon: Icons.person_outline,
              title: "Change Username",
              subtitle: "Change your username/handle",
              onTap: () => Get.toNamed(AppRoutes.user.changeUsername),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.lock_outline,
              title: "Privacy Settings",
              subtitle: "Manage your account privacy",
              onTap: () => Get.toNamed(AppRoutes.user.changePrivacy),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.email_outlined,
              title: "Change Email",
              subtitle: "Change your registered email address",
              onTap: () => Get.toNamed(AppRoutes.user.changeEmail),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.phone_android_outlined,
              title: "Change Phone Number",
              subtitle: "Change your registered phone number",
              onTap: () => Get.toNamed(AppRoutes.user.changePhone),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.badge_outlined,
              title: "Change Aadhaar Number",
              subtitle: "Change your verified Aadhaar number",
              onTap: () => Get.toNamed(AppRoutes.user.changeAadhaar),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.key_outlined,
              title: "Change Password",
              subtitle: "Change your account password",
              onTap: () => Get.toNamed(AppRoutes.auth.changePassword),
            ),
            const Divider(),
            _buildSettingTile(
              context,
              icon: Icons.lock_reset_outlined,
              title: "Reset Password",
              subtitle: "Reset password via verification",
              onTap: () => Get.toNamed(AppRoutes.auth.forgotPassword),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context, {
    required IconData icon,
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
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary(context).withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary(context), size: 20),
      ),
      title: AppText.bodyMedium(title, fontWeight: FontWeight.w500),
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
}
