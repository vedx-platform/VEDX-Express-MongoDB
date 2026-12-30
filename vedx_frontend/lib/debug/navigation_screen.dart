import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/app/theme/tokens/colors.dart';
import 'package:vedx_frontend/app/theme/tokens/text_styles.dart';
import 'package:vedx_frontend/core/storage/auth_storage.dart';
import 'package:vedx_frontend/debug/rough.dart';
import 'package:vedx_frontend/shared/components/app_bar.dart';
import 'package:vedx_frontend/shared/components/button.dart';
import 'package:vedx_frontend/shared/components/card.dart';
import 'package:vedx_frontend/shared/components/scaffold.dart';
import 'package:vedx_frontend/shared/components/text.dart';
import 'package:vedx_frontend/shared/widgets/glass.dart';

class NavigationScreen extends StatelessWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(
        title: 'Developer Navigation',
        centerTitle: true,
        showBackButton: false,
      ),
      body: const _NavigationBody(),
    );
  }
}

class _NavigationBody extends StatelessWidget {
  const _NavigationBody();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ..._buildCategorySections(context),
          AppCard(title: "AppBarV1"),
          const SizedBox(height: 32),
          AppButton(
            label: "AppBarV2",
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ExamplePage()));
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildCategorySections(BuildContext context) {
    final sections = [
      _CategorySection(title: "Auth", buttons: _authButtons),
      _CategorySection(title: "Users", buttons: _userButtons),
      _CategorySection(title: "Organization", buttons: _organizationButtons),
      _CategorySection(title: "Campus", buttons: _campusButtons),
      _CategorySection(
        title: "Academic Period",
        buttons: _academicPeriodButtons,
      ),
      _CategorySection(title: "Roles", buttons: _roleButtons),
      _CategorySection(title: "Membership", buttons: _membershipButtons),
      _CategorySection(title: "System", buttons: _systemButtons),
    ];

    return sections
        .map(
          (section) => Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: section,
          ),
        )
        .toList();
  }

  // ==================== NAVIGATION BUTTONS ====================
  List<_NavButtonData> _authButtons() => [
    _NavButtonData('Splash', AppRoutes.common.splash, Icons.star),
    _NavButtonData('Onboarding', AppRoutes.auth.onboarding, Icons.start),

    _NavButtonData('Login', AppRoutes.auth.login, Icons.login),
    _NavButtonData('Register', AppRoutes.auth.register, Icons.person_add),

    _NavButtonData(
      'Change Password',
      AppRoutes.auth.changePassword,
      Icons.change_circle,
    ),
    _NavButtonData(
      'Forgot Password',
      AppRoutes.auth.forgotPassword,
      Icons.lock_reset,
    ),
    _NavButtonData('Sessions', AppRoutes.auth.sessions, Icons.devices),
    _NavButtonData('Dashboard', AppRoutes.common.dashboard, Icons.dashboard),
  ];

  List<_NavButtonData> _userButtons() => [
    _NavButtonData('Users', AppRoutes.user.list, Icons.supervised_user_circle),
    _NavButtonData(
      'User Profile',
      AppRoutes.user.details(AuthStorage.activeUserId ?? '0'),
      Icons.person_pin,
    ),
    _NavButtonData(
      'My Permissions',
      AppRoutes.common.myPermissions,
      Icons.shield_outlined,
      {
        'userId': AuthStorage.activeUserId,
        'title': 'My Permissions',
        'readOnly': false,
      },
    ),

    _NavButtonData(
      'Linked Accounts',
      AppRoutes.common.accounts,
      Icons.account_tree_outlined,
    ),
    _NavButtonData(
      'User Settings',
      AppRoutes.common.userSettings,
      Icons.settings,
    ),
    _NavButtonData(
      'Change Privacy',
      AppRoutes.user.changePrivacy,
      Icons.privacy_tip_outlined,
    ),
    _NavButtonData(
      'Change Username',
      AppRoutes.user.changeUsername,
      Icons.alternate_email,
    ),
    _NavButtonData(
      'Change Email',
      AppRoutes.user.changeEmail,
      Icons.email_outlined,
    ),
    _NavButtonData(
      'Change Phone',
      AppRoutes.user.changePhone,
      Icons.phone_android,
    ),
    _NavButtonData(
      'Change Aadhaar',
      AppRoutes.user.changeAadhaar,
      Icons.fingerprint,
    ),
  ];

  List<_NavButtonData> _organizationButtons() => [
    _NavButtonData(
      'Organizations',
      AppRoutes.organization.list,
      Icons.business,
    ),
    _NavButtonData(
      'Add Organization',
      AppRoutes.organization.add,
      Icons.add_business,
    ),
  ];

  List<_NavButtonData> _campusButtons() => [
    _NavButtonData('Campuses', AppRoutes.campus.list, Icons.school),
    _NavButtonData('Add Campus', AppRoutes.campus.add, Icons.add_location_alt),
  ];

  List<_NavButtonData> _academicPeriodButtons() => [
    _NavButtonData(
      'Academic Periods',
      AppRoutes.academicPeriod.list,
      Icons.calendar_month,
    ),
    _NavButtonData(
      'Add Academic Period',
      AppRoutes.academicPeriod.add,
      Icons.add,
    ),
  ];

  List<_NavButtonData> _roleButtons() => [
    _NavButtonData('Roles', AppRoutes.role.list, Icons.admin_panel_settings),
    _NavButtonData('Add Role', AppRoutes.role.add, Icons.add),
  ];

  List<_NavButtonData> _membershipButtons() => [
    _NavButtonData(
      'Memberships List',
      AppRoutes.membership.list,
      Icons.people_alt,
    ),
    _NavButtonData(
      'Add Memberships',
      AppRoutes.membership.add,
      Icons.group_add,
    ),
    _NavButtonData(
      'Manage Memberships',
      AppRoutes.common.manageMembershipPermissions,
      Icons.security,
    ),
    _NavButtonData(
      'My Memberships',
      AppRoutes.membership.myMemberships,
      Icons.badge,
    ),
    _NavButtonData(
      'Invitations',
      AppRoutes.membership.invitations,
      Icons.mail_outline,
    ),
  ];

  List<_NavButtonData> _systemButtons() => [
    _NavButtonData(
      'Theme Settings',
      AppRoutes.common.themeSetting,
      Icons.contrast,
    ),
  ];
}

class _CategorySection extends StatelessWidget {
  final String title;
  final List<_NavButtonData> Function() buttons;

  const _CategorySection({required this.title, required this.buttons});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12, left: 4),
          child: Text(title, style: AppTextStyles.titleLarge(context)),
        ),
        _buildButtonList(context),
      ],
    );
  }

  Widget _buildButtonList(BuildContext context) {
    final buttonData = buttons();

    return GlassContainer(
      child: Column(
        children: [
          for (int i = 0; i < buttonData.length; i += 2)
            Container(
              decoration: BoxDecoration(
                border: Border(
                  bottom: i + 2 < buttonData.length
                      ? BorderSide(
                          color: AppColors.outline(
                            context,
                          ).withValues(alpha: 0.3),
                        )
                      : BorderSide.none,
                ),
              ),
              child: Row(
                children: [
                  _buildNavButton(context, buttonData[i], i % 4 == 0),
                  if (i + 1 < buttonData.length)
                    Container(
                      width: 1,
                      height: 60,
                      color: AppColors.outline(context).withValues(alpha: 0.3),
                    ),
                  if (i + 1 < buttonData.length)
                    _buildNavButton(
                      context,
                      buttonData[i + 1],
                      (i + 1) % 4 == 0,
                    ),
                  if (i + 1 >= buttonData.length) Expanded(child: Container()),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildNavButton(
    BuildContext context,
    _NavButtonData button,
    bool isLastInRow,
  ) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => Get.toNamed(button.route, arguments: button.arguments),
          borderRadius: BorderRadius.zero,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Row(
              children: [
                Icon(button.icon, size: 20, color: AppColors.primary(context)),
                const SizedBox(width: 12),
                Expanded(
                  child: AppText.bodyMedium(
                    button.label,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: AppColors.onSurfaceVariant(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================== DATA MODELS ====================
class _NavButtonData {
  final String label;
  final String route;
  final IconData icon;
  final dynamic arguments;

  const _NavButtonData(this.label, this.route, this.icon, [this.arguments]);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is _NavButtonData &&
          runtimeType == other.runtimeType &&
          label == other.label &&
          route == other.route &&
          arguments == other.arguments;

  @override
  int get hashCode => label.hashCode ^ route.hashCode ^ arguments.hashCode;
}
