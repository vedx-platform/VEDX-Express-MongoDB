import 'package:get/get.dart';
import 'package:vedx_frontend/app/routes/app_routes.dart';
import 'package:vedx_frontend/features/auth/auth_pages.dart';
import 'package:vedx_frontend/features/campus/campus_pages.dart';
import 'package:vedx_frontend/features/academic_period/academic_period_pages.dart';
import 'package:vedx_frontend/features/chat/chat_pages.dart';
import 'package:vedx_frontend/features/common_pages.dart';
import 'package:vedx_frontend/features/dashboard/dashboard_pages.dart';
import 'package:vedx_frontend/features/downloads/downloads_pages.dart';
import 'package:vedx_frontend/features/explore/explore_pages.dart';
import 'package:vedx_frontend/features/home/home_pages.dart';
import 'package:vedx_frontend/features/membership/membership_pages.dart';
import 'package:vedx_frontend/features/organization/organization_pages.dart';
import 'package:vedx_frontend/features/permission/permission_pages.dart';
import 'package:vedx_frontend/features/role/role_pages.dart';
import 'package:vedx_frontend/features/splash/splash_pages.dart';
import 'package:vedx_frontend/features/theme/theme_pages.dart';
import 'package:vedx_frontend/features/user/user_pages.dart';

class AppPages {
  AppPages._();

  static final initial = AppRoutes.auth.login;

  static final routes = <GetPage>[
    ...CommonPages.routes,
    ...AuthPages.routes,
    ...UserPages.routes,
    ...OrganizationPages.routes,
    ...CampusPages.routes,
    ...AcademicPeriodPages.routes,
    ...RolePages.routes,
    ...MembershipPages.routes,
    ...PermissionPages.routes,
    ...DashboardPages.routes,
    ...DownloadsPages.routes,
    ...ThemePages.routes,
    ...SplashPages.routes,
    ...ChatPages.routes,
    ...HomePages.routes,
    ...ExplorePages.routes,
  ];
}
