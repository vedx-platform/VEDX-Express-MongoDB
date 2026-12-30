// ==========================
// APP ROUTES ROOT
// ==========================
abstract class CrudRoutes {
  String get root;

  String get list => root;

  String get add => '$root/add';

  String get editPattern => '$root/:id/edit';

  String get detailsPattern => '$root/:id/details';

  String edit(String id) => '$root/$id/edit';

  String details(String id) => '$root/$id/details';
}

class AppRoutes {
  static final auth = AuthRoutes();
  static final organization = OrganizationRoutes();
  static final campus = CampusRoutes();
  static final academicPeriod = AcademicPeriodRoutes();
  static final role = RoleRoutes();
  static final membership = MembershipRoutes();
  static final user = UserRoutes();
  static final common = CommonRoutes();
}

class CommonRoutes {
  const CommonRoutes();

  static const root = '/common';

  String get splash => '$root/splash';
  String get permissionDenied => '$root/permission-denied';
  String get dashboard => '$root/dashboard';
  String get navigation => '$root/navigation';
  String get themeSetting => '$root/theme-setting';
  String get tempPopUp => '$root/pop-up-examples';
  String get profileEdit => '$root/profile/edit';
  String get userSettings => '$root/user-settings';
  String get accounts => '$root/accounts';
  String get myPermissions => '$root/my-permissions';
  String get managePermissions => '$root/manage-permissions';
  String get manageMembershipPermissions =>
      '$root/manage-membership-permissions';
  String get downloads => '$root/downloads';
}

class AuthRoutes {
  const AuthRoutes();

  static const root = '/auth';

  String get login => '$root/login';

  String get register => '$root/register';

  String get onboarding => '$root/onboarding';

  String get forgotPassword => '$root/forgot-password';

  String get changePassword => '$root/change-password';

  String get sessions => '$root/sessions';
}

class OrganizationRoutes extends CrudRoutes {
  @override
  String get root => '/organizations';
}

class CampusRoutes extends CrudRoutes {
  @override
  String get root => '/campuses';
}

class AcademicPeriodRoutes extends CrudRoutes {
  @override
  String get root => '/academic-periods';
}

class RoleRoutes extends CrudRoutes {
  @override
  String get root => '/roles';
}

class MembershipRoutes extends CrudRoutes {
  @override
  String get root => '/memberships';

  String get myMemberships => '$root/me/active';

  String get invitations => '$root/me/invitations';

  String get userMembershipsPattern => '$root/user/:userId';
}

class UserRoutes extends CrudRoutes {
  @override
  String get root => '/users';

  String get changeUsername => '$root/profile/change-username';
  String get changePrivacy => '$root/profile/change-privacy';
  String get changeEmail => '$root/profile/change-email';
  String get changePhone => '$root/profile/change-phone';
  String get changeAadhaar => '$root/profile/change-aadhaar';

  String get editBasicInfoPattern => '$root/:id/edit/basic-info';
  String get editPersonalPattern => '$root/:id/edit/personal';
  String get editCurrentAddressPattern => '$root/:id/edit/address/current';
  String get editPermanentAddressPattern => '$root/:id/edit/address/permanent';
  String get editFatherPattern => '$root/:id/edit/family/father';
  String get editMotherPattern => '$root/:id/edit/family/mother';
  String get editEmergencyPattern => '$root/:id/edit/emergency';
  String get editEducationPattern => '$root/:id/edit/education';
  String get editSkillsPattern => '$root/:id/edit/skills';

  String editBasicInfo(String id) => '$root/$id/edit/basic-info';
  String editPersonal(String id) => '$root/$id/edit/personal';
  String editCurrentAddress(String id) => '$root/$id/edit/address/current';
  String editPermanentAddress(String id) => '$root/$id/edit/address/permanent';
  String editFather(String id) => '$root/$id/edit/family/father';
  String editMother(String id) => '$root/$id/edit/family/mother';
  String editEmergency(String id) => '$root/$id/edit/emergency';
  String editEducation(String id) => '$root/$id/edit/education';
  String editSkills(String id) => '$root/$id/edit/skills';
}
