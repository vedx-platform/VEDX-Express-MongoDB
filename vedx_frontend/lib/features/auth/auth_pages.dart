import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/auth/presentation/change_password/change_password_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/change_password/change_password_page.dart';
import 'package:vedx_frontend/features/auth/presentation/forgot_password/forgot_password_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/forgot_password/forgot_password_page.dart';
import 'package:vedx_frontend/features/auth/presentation/login/login_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/login/login_page.dart';
import 'package:vedx_frontend/features/auth/presentation/onboarding/onboarding_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/onboarding/onboarding_page.dart';
import 'package:vedx_frontend/features/auth/presentation/register/register_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/register/register_page.dart';
import 'package:vedx_frontend/features/auth/presentation/sessions/devices_sessions_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/sessions/devices_sessions_page.dart';
import 'package:vedx_frontend/features/auth/presentation/linked_accounts/linked_accounts_binding.dart';
import 'package:vedx_frontend/features/auth/presentation/linked_accounts/linked_accounts_page.dart';

class AuthPages {
  AuthPages._();

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.auth.login,
      page: () => LoginPage(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: AppRoutes.auth.register,
      page: () => const UserRegistrationPage(),
      binding: UserRegistrationBinding(),
    ),
    GetPage(
      name: AppRoutes.auth.onboarding,
      page: () => OnboardingPage(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: AppRoutes.auth.forgotPassword,
      page: () => ForgotPasswordPage(),
      binding: ForgotPasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.auth.changePassword,
      page: () => const ChangePasswordPage(),
      binding: ChangePasswordBinding(),
    ),
    GetPage(
      name: AppRoutes.auth.sessions,
      page: () => const DevicesSessionsPage(),
      binding: DevicesSessionsBinding(),
    ),
    GetPage(
      name: AppRoutes.common.accounts,
      page: () => const LinkedAccountsPage(),
      binding: LinkedAccountsBinding(),
    ),
  ];
}
