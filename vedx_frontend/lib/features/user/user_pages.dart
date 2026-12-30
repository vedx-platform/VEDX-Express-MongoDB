import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/permission/data/enums/permission_enum.dart';
import 'package:vedx_frontend/features/permission/presentation/middleware/permission_middleware.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/edit_profile_binding.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_basic_info_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_personal_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_current_address_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_permanent_address_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_father_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_mother_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_emergency_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_education_page.dart';
import 'package:vedx_frontend/features/user/presentation/edit_profile/screens/edit_skills_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/settings_binding.dart';
import 'package:vedx_frontend/features/user/presentation/settings/settings_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account/change_privacy_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account/change_username_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account/change_email_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account/change_phone_page.dart';
import 'package:vedx_frontend/features/user/presentation/settings/account/change_aadhaar_page.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_binding.dart';
import 'package:vedx_frontend/features/user/presentation/user_details/user_details_page.dart';
import 'package:vedx_frontend/features/user/presentation/user_management/user_management_binding.dart';
import 'package:vedx_frontend/features/user/presentation/user_management/user_management_page.dart';

class UserPages {
  UserPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.user.list,
      page: () => const UserManagementPage(),
      binding: UserManagementBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userRead),
      ],
    ),
    GetPage(
      name: AppRoutes.user.detailsPattern,
      page: () => const UserDetailsPage(),
      binding: UserProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userRead),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editPattern,
      page: () => const UserDetailsPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editBasicInfoPattern,
      page: () => const EditBasicInfoPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editPersonalPattern,
      page: () => const EditPersonalPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editCurrentAddressPattern,
      page: () => const EditCurrentAddressPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editPermanentAddressPattern,
      page: () => const EditPermanentAddressPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editFatherPattern,
      page: () => const EditFatherPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editMotherPattern,
      page: () => const EditMotherPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editEmergencyPattern,
      page: () => const EditEmergencyPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editEducationPattern,
      page: () => const EditEducationPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.user.editSkillsPattern,
      page: () => const EditSkillsPage(),
      binding: EditProfileBinding(),
      middlewares: [
        PermissionMiddleware(requiredPermission: Permission.userUpdate),
      ],
    ),
    GetPage(
      name: AppRoutes.common.userSettings,
      page: () => const SettingsPage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.common.profileEdit,
      page: () => const UserDetailsPage(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.user.changeUsername,
      page: () => const ChangeUsernamePage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.user.changePrivacy,
      page: () => const ChangePrivacyPage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.user.changeEmail,
      page: () => const ChangeEmailPage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.user.changePhone,
      page: () => const ChangePhonePage(),
      binding: SettingsBinding(),
    ),
    GetPage(
      name: AppRoutes.user.changeAadhaar,
      page: () => const ChangeAadhaarPage(),
      binding: SettingsBinding(),
    ),
  ];
}
